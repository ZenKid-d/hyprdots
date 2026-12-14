-- Local overrides, loaded after modules/keybinds.lua by hyprland.lua.
-- Panels that are not used: drop their keys, keep the shell's own functions
-- reachable from Settings. Delete a line to bring a key back.

hl.unbind("SUPER + G")          -- games
hl.unbind("SUPER + SHIFT + P")  -- pet
hl.unbind("SUPER + S")          -- notes
hl.unbind("SUPER + K")          -- task board
hl.unbind("SUPER + SHIFT + W")  -- camera effects

-- Lid: with no other screen, just blank the panel; logind is told to ignore
-- the lid (20-impasto-lid.conf), so the session stays up. With a second
-- screen the shell still moves workspaces over as usual.
hl.unbind("switch:on:Lid Switch")
hl.unbind("switch:off:Lid Switch")

local function internal_only()
    local monitors = hl.get_monitors() or {}
    if #monitors <= 1 then
        return true
    end
    for _, monitor in ipairs(monitors) do
        local name = monitor.name or ""
        if not (name:match("^eDP") or name:match("^DSI") or name:match("^LVDS")) then
            return false
        end
    end
    return true
end

hl.bind("switch:on:Lid Switch", function()
    if internal_only() then
        hl.dispatch(hl.dsp.exec_cmd("hyprctl dispatch dpms off"))
    else
        hl.dispatch(hl.dsp.global("quickshell:lidClosed"))
    end
end, { locked = true, description = "Session · The laptop lid was closed" })

hl.bind("switch:off:Lid Switch", function()
    if internal_only() then
        hl.dispatch(hl.dsp.exec_cmd("hyprctl dispatch dpms on"))
    else
        hl.dispatch(hl.dsp.global("quickshell:lidOpened"))
    end
end, { locked = true, description = "Session · The laptop lid was opened" })


-- YouTube: no blur and no glass while its tab is the focused window. The
-- per-window tag above is not enough here, so the effect is switched for the
-- whole compositor and restored as soon as the title or the focus changes.
--
-- A game gets the shell's own game mode instead: animations, spectrum, pet,
-- shadows and blur all go off at once. It is switched on while a game window
-- is focused and off when it stops being focused, but only if this code was
-- what switched it on — a manual SUPER + SHIFT + G is left alone.

local function is_youtube(window)
    if not window then
        return false
    end
    local class = window.class or ""
    local title = window.title or ""
    local browser = class:match("^helium$") or class:match("^google%-chrome$")
        or class:match("^chrome%-") or class:match("^chromium$") or class:match("^firefox$")
    return browser ~= nil and title:find("YouTube", 1, true) ~= nil
end

local GAME_CLASSES = {
    "^steam_proton$", "^steam_app_", "^gamescope$", "^osu!$",
    "^dota2$", "^cs2$", "^umu%-launcher",
}

local function is_game(window)
    if not window then
        return false
    end
    local class = window.class or ""
    for _, pattern in ipairs(GAME_CLASSES) do
        if class:match(pattern) then
            return true
        end
    end
    return false
end

-- The shell's game mode, as its settings file holds it right now.
local function shell_game_mode()
    local state = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
    local file = io.open(state .. "/quickshell/settings.json")
    if not file then
        return false
    end
    local text = file:read("a")
    file:close()
    return text:match('"gameMode"%s*:%s*true') ~= nil
end

local auto_game = false

local function sync_game_mode(window, now)
    local in_game = is_game(window)
    if in_game and not now then
        hl.dispatch(hl.dsp.global("quickshell:game"))
        auto_game = true
    elseif not in_game and now and auto_game then
        hl.dispatch(hl.dsp.global("quickshell:game"))
        auto_game = false
    elseif not now then
        auto_game = false
    end
end

local function push_effects(wanted)
    hl.config({
        decoration = {
            blur = { enabled = wanted },
            -- On YouTube the browser is fully opaque: no wallpaper showing
            -- through the video. Elsewhere the rice's glass levels come back.
            active_opacity   = wanted and 0.90 or 1.0,
            inactive_opacity = wanted and 0.80 or 1.0,
        },
    })
    if hl.plugin.hyprglass ~= nil then
        hl.plugin.hyprglass.config({ enabled = wanted })
    end
end

-- Poll instead of trusting an event: the shell re-pushes blur/glass whenever
-- settings change or the config reloads, and can undo a one-shot switch.
-- Reading the live option and correcting it keeps the two in step.
hl.timer(function()
    local active = hl.get_active_window()
    local game_on = shell_game_mode()
    sync_game_mode(active, game_on)
    -- While game mode is on it owns the effects; do not fight it.
    if game_on then
        return
    end
    local wanted = not is_youtube(active)
    local opacity = wanted and 0.90 or 1.0
    if hl.get_config("decoration:blur:enabled") ~= wanted
        or hl.get_config("decoration:active_opacity") ~= opacity then
        push_effects(wanted)
    end
end, { timeout = 400, type = "repeat" })
