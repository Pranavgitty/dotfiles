-- Quickshell components and personal launcher shortcuts.
-- Loaded by ~/.config/hypr/hyprland.lua via require("hyprland.dotfiles").

hl.on("hyprland.start", function()
    -- CyberNotif owns org.freedesktop.Notifications; launch it before CyberBar.
    hl.exec_cmd("~/.local/bin/cybernotif start")
    hl.exec_cmd("~/.local/bin/cyberbar start")
end)

-- Rofi application launcher.
hl.bind("SUPER + Space", hl.dsp.exec_cmd("rofi -show drun"))

-- RipperCPU process HUD.
hl.bind("SUPER + SHIFT + Escape", hl.dsp.exec_cmd("~/.local/bin/rippercpu toggle"))

-- CyberNotif popup controls and message history HUD.
hl.bind("SUPER + ALT + E", hl.dsp.exec_cmd("~/.local/bin/cybernotif read"))
hl.bind("SUPER + ALT + X", hl.dsp.exec_cmd("~/.local/bin/cybernotif dismiss"))
hl.bind("mouse:272", hl.dsp.exec_cmd("~/.local/bin/cybernotif click"), { non_consuming = true })
hl.bind("SUPER + ALT + M", hl.dsp.exec_cmd("~/.local/bin/cybernotif hud"))

-- Blur behind CyberBar's layer surface.
hl.layer_rule({ match = { namespace = "^cyberbar$" }, blur = true, ignore_alpha = 0.2 })
