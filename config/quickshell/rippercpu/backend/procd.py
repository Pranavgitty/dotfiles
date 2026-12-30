#!/usr/bin/env python3
"""RipperCPU process sampler.

Long-lived daemon spawned once by the RipperCPU Quickshell UI. Every tick it
reads /proc and /sys directly (no ps/top spawning), computes per-interval CPU
percentages from utime/stime deltas, and prints one JSON object per line on
stdout. Commands arrive on stdin, one per line:

    kill <pid>   send SIGKILL (refused for pid 1, this daemon and its parent)
    logs         emit the last 200 journal lines (journalctl, read-only)
    quit         exit

Usage: procd.py [tick_ms] [top_n]
"""
import json
import os
import pwd
import select
import signal
import socket
import subprocess
import sys
import time

TICK = int(sys.argv[1]) / 1000 if len(sys.argv) > 1 else 0.9
TOP_N = int(sys.argv[2]) if len(sys.argv) > 2 else 20
PAGE = os.sysconf("SC_PAGE_SIZE")
CLK = os.sysconf("SC_CLK_TCK")
NCPU = os.cpu_count() or 1
SELF = os.getpid()
PARENT = os.getppid()
PROTECTED = {0, 1, SELF, PARENT}

def rd(path, default=""):
    try:
        with open(path) as f:
            return f.read()
    except OSError:
        return default

def emit(obj):
    sys.stdout.write(json.dumps(obj, separators=(",", ":")) + "\n")
    sys.stdout.flush()

def run(cmd, timeout=3):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, shell=isinstance(cmd, str)).stdout.strip()
    except Exception:
        return ""

# ---------------------------------------------------------------- cpu / mem / net
def cpu_snap():
    total, idle = [], []
    for line in rd("/proc/stat").split("\n"):
        if not line.startswith("cpu"):
            continue
        f = line.split()
        n = [int(x) for x in f[1:9]]
        total.append(sum(n))
        idle.append(n[3] + n[4])
    return total, idle

def meminfo():
    mi = {}
    for line in rd("/proc/meminfo").split("\n"):
        p = line.split()
        if len(p) >= 2 and p[0].endswith(":"):
            mi[p[0][:-1]] = int(p[1])
    return mi

def net_snap():
    rx = tx = 0
    for line in rd("/proc/net/dev").split("\n")[2:]:
        i = line.find(":")
        if i < 0:
            continue
        name = line[:i].strip()
        if name == "lo":
            continue
        f = line[i + 1:].split()
        rx += int(f[0]); tx += int(f[8])
    return rx, tx, time.monotonic()

def cpu_temp():
    for z in range(6):
        try:
            v = int(rd(f"/sys/class/thermal/thermal_zone{z}/temp").strip())
        except ValueError:
            continue
        if 1000 < v < 150000:
            return round(v / 1000)
    return 0

def cpu_mhz():
    try:
        return round(int(rd("/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq").strip()) / 1000)
    except ValueError:
        for line in rd("/proc/cpuinfo").split("\n"):
            if line.startswith("cpu MHz"):
                return round(float(line.split(":")[1]))
    return 0

def mbps(bps):
    m = bps * 8 / 1e6
    return f"{m:.0f}" if m >= 100 else f"{m:.1f}"

def fmt_up(secs):
    d, h, m = int(secs // 86400), int(secs % 86400 // 3600), int(secs % 3600 // 60)
    return f"{d}d {h}h {m}m" if d else f"{h}h {m}m"

# ---------------------------------------------------------------- processes
_users = {}
def user_of(uid):
    if uid not in _users:
        try:
            _users[uid] = pwd.getpwuid(uid).pw_name
        except KeyError:
            _users[uid] = str(uid)
    return _users[uid]

prev_ticks = {}   # pid -> (utime+stime)

def proc_scan(dcpu_total, mem_total_kb, selected):
    """Return top processes by interval CPU, plus the selected pid if present."""
    cur = {}
    rows = []
    for name in os.listdir("/proc"):
        if not name.isdigit():
            continue
        pid = int(name)
        stat = rd(f"/proc/{pid}/stat")
        if not stat:
            continue
        # comm may contain spaces/parens: split on the last ')'
        lp = stat.rfind(")")
        comm = stat[stat.find("(") + 1:lp]
        f = stat[lp + 2:].split()
        state = f[0]
        ppid = int(f[1])
        ticks = int(f[11]) + int(f[12])
        threads = int(f[17])
        rss = int(f[21]) * PAGE
        cur[pid] = ticks
        prev = prev_ticks.get(pid)
        # % of whole machine (100 = every core busy), like the original's %cpu / NCORES
        cpu = 100.0 * (ticks - prev) / dcpu_total if (prev is not None and dcpu_total > 0) else 0.0
        rows.append({
            "pid": pid, "ppid": ppid, "name": comm, "state": state, "threads": threads,
            "cpu": round(max(0.0, cpu), 1),
            "mem": round(100.0 * rss / 1024 / mem_total_kb, 1) if mem_total_kb else 0.0,
            "rss": rss,
        })
    prev_ticks.clear(); prev_ticks.update(cur)
    rows.sort(key=lambda r: (-r["cpu"], -r["rss"]))
    top = rows[:TOP_N]
    sel = None
    if selected:
        sel = next((r for r in rows if r["pid"] == selected), None)
        if sel is not None:
            try:
                st = os.stat(f"/proc/{selected}")
                sel["user"] = user_of(st.st_uid)
            except OSError:
                pass
            cmd = rd(f"/proc/{selected}/cmdline").replace("\0", " ").strip()
            sel["cmdline"] = cmd[:200]
    return top, sel, len(rows)

# ---------------------------------------------------------------- disks / static info
def disks():
    out, seen = [], set()
    for line in rd("/proc/mounts").split("\n"):
        p = line.split()
        if len(p) < 3:
            continue
        dev, mnt, fs = p[0], p[1], p[2]
        if fs in ("tmpfs", "devtmpfs", "efivarfs", "squashfs", "overlay", "proc", "sysfs", "cgroup2", "devpts",
                  "securityfs", "pstore", "bpf", "autofs", "mqueue", "hugetlbfs", "debugfs", "tracefs", "configfs",
                  "fusectl", "binfmt_misc", "ramfs", "nsfs", "portal", "fuse.portal", "fuse.gvfsd-fuse"):
            continue
        if not dev.startswith("/") or dev in seen:
            continue
        try:
            sv = os.statvfs(mnt)
        except OSError:
            continue
        size = sv.f_blocks * sv.f_frsize
        if size <= 0:
            continue
        seen.add(dev)
        used = size - sv.f_bfree * sv.f_frsize
        out.append({"mount": mnt, "frac": used / size, "used": used / 1e9, "size": size / 1e9})
        if len(out) >= 4:
            break
    return out

def local_ip():
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("1.1.1.1", 53))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except OSError:
        return "—"

def sys_info():
    ci = rd("/proc/cpuinfo")
    def cpuf(key):
        for line in ci.split("\n"):
            if line.startswith(key):
                return line.split(":", 1)[1].strip()
        return ""
    distro = "—"
    for line in rd("/etc/os-release").split("\n"):
        if line.startswith("PRETTY_NAME="):
            distro = line.split("=", 1)[1].strip().strip('"')
    try:
        maxf = int(rd("/sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq").strip()) / 1e6
        maxf = f"{maxf:.2f}GHz"
    except ValueError:
        maxf = "—"
    cache = rd("/sys/devices/system/cpu/cpu0/cache/index3/size").strip() or rd("/sys/devices/system/cpu/cpu0/cache/index2/size").strip() or "—"
    gpu_line = run("lspci 2>/dev/null | grep -Ei 'vga|3d|display' | head -1 | sed 's/^.*: //'")
    gpu_drv = run("lspci -k 2>/dev/null | grep -A3 -Ei 'vga|3d|display' | grep 'Kernel driver in use' | head -1 | cut -d: -f2")
    vram = run("cat /sys/class/drm/card*/device/mem_info_vram_total 2>/dev/null | head -1")
    try:
        vram = f"{int(vram) / 1073741824:.1f}G"
    except ValueError:
        vram = "—"
    hv = run("hyprctl version -j 2>/dev/null")
    try:
        wm = "Hyprland " + json.loads(hv).get("version", "")
    except Exception:
        wm = "Hyprland"
    bat = run("cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -1")
    cores = cpuf("cpu cores")
    return {
        "host": socket.gethostname(), "user": user_of(os.getuid()), "distro": distro,
        "kernel": os.uname().release, "arch": os.uname().machine,
        "cpu": cpuf("model name") or "—", "coresPhys": cores or "—", "threads": NCPU,
        "maxFreq": maxf, "cache": cache, "gpu": gpu_line or "—", "gpuDriver": gpu_drv.strip() or "—",
        "gpuVram": vram, "wm": wm, "session": os.environ.get("XDG_SESSION_TYPE", "—"),
        "shell": os.path.basename(os.environ.get("SHELL", "—")), "term": os.environ.get("TERM", "—") or "—",
        "pkgs": run("pacman -Q 2>/dev/null | wc -l") or "—", "localIp": local_ip(),
        "battery": f"{bat}%" if bat else "N/A",
    }

HAS_NVSMI = bool(run("command -v nvidia-smi"))
def gpu_load():
    v = run("cat /sys/class/drm/card*/device/gpu_busy_percent 2>/dev/null | head -1")
    if v.isdigit():
        return int(v)
    if HAS_NVSMI:
        v = run(["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu", "--format=csv,noheader,nounits"], timeout=2)
        try:
            u, t = [x.strip() for x in v.split(",")]
            return {"load": int(float(u)), "temp": f"{t}°C"}
        except Exception:
            return -1
    a = run("cat /sys/class/drm/card*/device/drm/*/gt_act_freq_mhz 2>/dev/null | head -1")
    m = run("cat /sys/class/drm/card*/device/drm/*/gt_max_freq_mhz 2>/dev/null | head -1")
    if a.isdigit() and m.isdigit() and int(m) > 0:
        return round(int(a) / int(m) * 100)
    return -1

# ---------------------------------------------------------------- commands
def do_kill(pid):
    if pid in PROTECTED or pid <= 1:
        return {"type": "killed", "pid": pid, "ok": False, "err": "PROTECTED PROCESS"}
    try:
        os.kill(pid, signal.SIGKILL)
        return {"type": "killed", "pid": pid, "ok": True}
    except ProcessLookupError:
        return {"type": "killed", "pid": pid, "ok": False, "err": "NO SUCH PROCESS"}
    except PermissionError:
        return {"type": "killed", "pid": pid, "ok": False, "err": "PERMISSION DENIED"}
    except OSError as e:
        return {"type": "killed", "pid": pid, "ok": False, "err": str(e).upper()}

def do_logs():
    out = run(["journalctl", "-n", "200", "--no-pager"], timeout=5)
    emit({"type": "logs", "lines": [l for l in out.split("\n") if l]})

# ---------------------------------------------------------------- main loop
def main():
    selected = 0
    emit({"type": "sysinfo", **sys_info()})
    prev_cpu = cpu_snap()
    prev_net = net_snap()
    n = 0
    dks = disks()
    while True:
        # wait for the next tick, servicing stdin commands meanwhile
        deadline = time.monotonic() + TICK
        while True:
            left = deadline - time.monotonic()
            if left <= 0:
                break
            r, _, _ = select.select([sys.stdin], [], [], left)
            if not r:
                break
            line = sys.stdin.readline()
            if not line:
                return
            parts = line.strip().split()
            if not parts:
                continue
            if parts[0] == "quit":
                return
            if parts[0] == "logs":
                do_logs()
            elif parts[0] == "select" and len(parts) > 1 and parts[1].isdigit():
                selected = int(parts[1])
            elif parts[0] == "kill" and len(parts) > 1 and parts[1].isdigit():
                emit(do_kill(int(parts[1])))

        n += 1
        total, idle = cpu_snap()
        pct = []
        for i in range(min(len(total), len(prev_cpu[0]))):
            dt = total[i] - prev_cpu[0][i]; di = idle[i] - prev_cpu[1][i]
            pct.append(max(0, min(100, round(100 * (dt - di) / dt))) if dt > 0 else 0)
        dcpu_total = total[0] - prev_cpu[0][0]
        prev_cpu = (total, idle)

        mi = meminfo()
        mem_t = mi.get("MemTotal", 1)
        mem_u = mem_t - mi.get("MemAvailable", mem_t)

        rx, tx, t = net_snap()
        dt = max(1e-6, t - prev_net[2])
        down = max(0, (rx - prev_net[0]) / dt); up = max(0, (tx - prev_net[1]) / dt)
        prev_net = (rx, tx, t)

        procs, sel, count = proc_scan(dcpu_total, mem_t, selected)
        if n % 10 == 1:
            dks = disks()
        gl = gpu_load() if n % 2 == 1 else None
        la = rd("/proc/loadavg").split()

        emit({
            "type": "tick",
            "cpu": pct[0] if pct else 0, "cores": pct[1:],
            "memU": mem_u, "memT": mem_t, "memCache": mi.get("Cached", 0) + mi.get("Buffers", 0),
            "swapU": mi.get("SwapTotal", 0) - mi.get("SwapFree", 0), "swapT": mi.get("SwapTotal", 0),
            "up": mbps(up), "down": mbps(down), "upMbps": up * 8 / 1e6, "downMbps": down * 8 / 1e6,
            "temp": cpu_temp(), "mhz": cpu_mhz(),
            "load": "  ".join(la[:3]) if len(la) >= 3 else "—",
            "uptime": fmt_up(float(rd("/proc/uptime").split()[0] or 0)),
            "procs": procs, "sel": sel, "procCount": count, "disks": dks,
            "gpu": gl,
        })

if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, BrokenPipeError):
        pass
