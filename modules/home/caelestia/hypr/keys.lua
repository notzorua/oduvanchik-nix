local function bind(keys, description, command, options)
    options = options or {}
    options.description = description
    hl.bind(keys, hl.dsp.exec_cmd(command), options)
end

bind("SUPER + D", "Open launcher", "caelestia shell drawers toggle launcher")
bind("SUPER + N", "Open notifications", "caelestia shell drawers toggle sidebar")
bind("SUPER + V", "Open clipboard history", "caelestia clipboard")
bind("SUPER + W", "Wallpaper and style (Nexus)", "caelestia shell nexus open")
bind("CTRL + ALT + Delete", "Open session menu", "caelestia shell drawers toggle session")
bind("SUPER + ALT + Backslash", "Picture in picture", "caelestia resizer pip")
bind("SUPER + Period", "Choose emoji", "caelestia emoji -p")

bind("SUPER + ALT + V", "Delete clipboard entry", "caelestia clipboard -d")
bind("SUPER + ALT + R", "Record selection", "caelestia record -s")
bind("CTRL + ALT + R", "Record desktop", "caelestia record")
bind("SUPER + SHIFT + ALT + R", "Record region", "caelestia record -r")
hl.bind("CTRL + ALT + C", hl.dsp.global("caelestia:clearNotifs"), { description = "Clear notifications", locked = true })

local switcher = "rofi -show window -kb-row-down Alt+Tab -kb-row-up Alt+ISO_Left_Tab -kb-accept-entry 'Return,!Alt_L,!Alt_R'"
bind("ALT + Tab", "Choose next window", switcher .. " -selected-row 1")
bind("ALT + SHIFT + Tab", "Choose previous window", switcher .. " -selected-row -1")

local volumeUp = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 2%+"
local volumeDown = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"
bind("XF86AudioRaiseVolume", "Increase volume", volumeUp, { repeating = true })
bind("XF86AudioLowerVolume", "Decrease volume", volumeDown, { repeating = true })
bind("SUPER + F11", "Increase volume", volumeUp, { repeating = true })
bind("SUPER + F12", "Decrease volume", volumeDown, { repeating = true })
bind("XF86AudioMute", "Mute output", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
bind("XF86AudioMicMute", "Mute microphone", "toggle-mic")
return function(laptopBacklight)
    local backlight = laptopBacklight or "brightnessctl -c backlight"
    bind("SUPER + XF86MonBrightnessUp", "Maximum brightness", backlight .. " set 100%", { locked = true })
    bind("SUPER + XF86MonBrightnessDown", "Minimum brightness", backlight .. " set 1%", { locked = true })

    for _, key in ipairs({ { "Up", "10%+" }, { "Down", "10%-" } }) do
        local direction, step = table.unpack(key)
        local dispatcher = laptopBacklight
            and hl.dsp.exec_cmd(backlight .. " set " .. step)
            or hl.dsp.global("caelestia:brightness" .. direction)
        hl.bind("XF86MonBrightness" .. direction, dispatcher,
            { description = "Adjust brightness", locked = true, repeating = true })
    end
end
