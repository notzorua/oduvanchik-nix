do
    hl.unbind("ALT + Tab")
    hl.unbind("ALT + SHIFT + Tab")
    hl.layer_rule({ match = { namespace = "^caelestia-window-switcher$" }, blur = true, ignore_alpha = 0.01 })

    local windows, selected, monitor, escape
    local prefix = "caelestia-switcher "
    local function publish()
        local slots = { monitor }
        -- Only send the visible arc, even with hundreds of open windows.
        for offset = -math.min(2, (#windows - 1) // 2), math.min(2, #windows // 2) do
            local index = (selected - 1 + offset) % #windows + 1
            slots[#slots + 1] = offset .. ":" .. windows[index]
        end
        hl.dispatch(hl.dsp.event(prefix .. table.concat(slots, " ")))
    end

    local function finish(confirm)
        if not windows then return end
        local address = windows[selected]
        windows = nil
        escape:set_enabled(false)
        hl.dispatch(hl.dsp.event(prefix .. "close"))
        if confirm and address then
            local window = hl.get_window("address:" .. address)
            if window and window.mapped then
                hl.dispatch(hl.dsp.focus({ window = window }))
            end
        end
    end

    local function step(direction)
        if not windows then
            local candidates = {}
            for _, window in ipairs(hl.get_windows()) do
                if window.mapped and not window.hidden and window.workspace then
                    candidates[#candidates + 1] = window
                end
            end
            if #candidates == 0 then return end
            local output = hl.get_active_monitor()
            if not output then return end
            table.sort(candidates, function(a, b)
                local x, y = a.focus_history_id, b.focus_history_id
                if x == y then return a.address < b.address end
                if x < 0 then return false end
                if y < 0 then return true end
                return x < y
            end)
            windows, selected, monitor = {}, direction > 0 and 0 or 1, output.name
            for i, window in ipairs(candidates) do
                windows[i] = window.address
                if window.active then selected = i end
            end
            escape:set_enabled(true)
        end
        selected = (selected - 1 + direction) % #windows + 1
        publish()
    end

    escape = hl.bind("Escape", function() finish(false) end, { ignore_mods = true })
    escape:set_enabled(false)
    hl.bind("ALT + Tab", function() step(1) end, { description = "Choose next window" })
    hl.bind("ALT + SHIFT + Tab", function() step(-1) end, { description = "Choose previous window" })

    -- input.keyboard.key uses XKB keycodes (evdev + 8). It fires even if
    -- the overlay has not mapped yet or both events arrive in one frame.
    local altDown = {}
    hl.on("input.keyboard.key", function(code, _, state)
        if code ~= 64 and code ~= 108 then return end
        altDown[code] = state ~= 0 or nil
        if state == 0 and not next(altDown) then finish(true) end
    end)
    hl.on("window.close", function(window)
        if not windows then return end
        for i, address in ipairs(windows) do
            if address == window.address then
                table.remove(windows, i)
                if #windows == 0 then finish(false); return end
                if i < selected then selected = selected - 1 end
                selected = math.min(selected, #windows)
                publish()
                return
            end
        end
    end)
    hl.on("monitor.removed", function(output)
        if windows and output.name == monitor then finish(false) end
    end)
    hl.on("config.unload", function() finish(false) end)
end
