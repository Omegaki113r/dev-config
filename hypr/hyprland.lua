-- Hyprland Lua config (Hyprland >= 0.57 dropped the hyprlang hyprland.conf format).
-- Ported from the previous hyprland.conf in this repo.
-- Reference: https://wiki.hypr.land/configuring/
-- API stubs (for lua-language-server): /usr/share/hypr/stubs/hl.meta.lua

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
-- "preferred" = the monitor's native mode, so this works for whichever panel is on HDMI-A-1
-- (previously hardcoded 3840x1600@60, which a 1080p monitor cannot display)
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

hl.monitor({
    output    = "DP-2",
    mode      = "1920x1080@60",
    position  = "auto",
    scale     = "auto",
    transform = 1,
})

-- ViewSonic XG2405: run it at its full 144Hz ("preferred" picks 60Hz).
-- Matched by description so it applies on any port; must come after the HDMI-A-1 rule (a later matching rule wins).
hl.monitor({
    output   = "desc:ViewSonic Corporation XG2405 W9Q221340383",
    mode     = "1920x1080@144",
    position = "auto",
    scale    = 1,
})

-- Fallback for any other monitor that gets plugged in
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "rofi"


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("quickshell")
    hl.exec_cmd("hypridle")     -- only for `loginctl lock-session`; no idle actions (hypridle.conf)
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/
-- hl.config({ ecosystem = { enforce_permissions = true } })
-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in  = 2,
        gaps_out = 2,

        border_size = 1,

        col = {
            active_border   = "rgba(FFFFFFFF)",
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border = false,
        allow_tearing    = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2, -- min 1; 2 = circular corners (0 is rejected since 0.57)

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled           = true,
            size              = 8,
            passes            = 2,
            noise             = 0.08,
            contrast          = 1.0,
            vibrancy          = 0.8,
            new_optimizations = true,
        },
    },

    animations = {
        enabled = true,
    },
})

-- See https://wiki.hypr.land/configuring/core/animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}  } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })


--------------------------
---- WORKSPACE RULES -----
--------------------------

-- See https://wiki.hypr.land/configuring/core/rules/workspace-rules/
-- hl.workspace_rule({ workspace = "r[3-6]",  monitor = "HDMI-A-1", default = true })
-- hl.workspace_rule({ workspace = "r[7-10]", monitor = "DP-2",     default = true })
-- 1-5 on HDMI-A-1, 6-10 on DP-2: matches the quickshell workspace bars (quickshell/shell.qml).
-- When DP-2 is unplugged, Hyprland puts 6-10 on HDMI-A-1 and that bar shows all ten.
hl.workspace_rule({ workspace = "1",       monitor = "HDMI-A-1", default = true })
hl.workspace_rule({ workspace = "r[2-5]",  monitor = "HDMI-A-1" })
hl.workspace_rule({ workspace = "6",       monitor = "DP-2",     default = true })
hl.workspace_rule({ workspace = "r[7-10]", monitor = "DP-2" })


-------------------------------
---- FULLSCREEN WORKSPACES ----
-------------------------------

-- Workspace 1 is "home" and tiles. Workspaces 2 and up never tile: their window
-- fills all the space between the top and bottom bars (monocle layout).
--  - ALT+RETURN on home moves the focused window to the first empty workspace
--    (2, 3, ... 10, then 11, 12, ... as needed) and the view follows it;
--    ALT+RETURN on workspace 2+ sends the window back home
--  - an app going fullscreen by itself (F11, fullscreen video) on home also gets
--    its own workspace, but keeps the bars: the app hides its own toolbars
--    ("fake" fullscreen) while the window stays between the bars. Leaving
--    fullscreen in the app keeps it on its workspace; ALT+RETURN takes it home
-- The quickshell workspace bar shows home as a house and lists 11+ when they exist.
local HOME_WORKSPACE = 1
local pendingChecks = {}        -- address -> timer (kept referenced until it fires)

hl.workspace_rule({ workspace = "r[2-99]", layout = "monocle" })

local function first_free_workspace()
    local used = {}
    for _, ws in ipairs(hl.get_workspaces()) do
        if ws.id and ws.windows > 0 then used[ws.id] = true end
    end
    local id = HOME_WORKSPACE + 1
    while used[id] do id = id + 1 end
    return id
end

local function set_app_fullscreen(address, on)
    hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 0, client = on and 2 or 0, window = "address:" .. address }))
end

-- Moving a window clears the app's fullscreen flag without telling the app,
-- which then ignores its own fullscreen key. So: an app in (fake) fullscreen
-- leaves fullscreen before it goes home, and is put back into it elsewhere.
local function move_window(address, workspace)
    local window = hl.get_window("address:" .. address)
    if not window then return end
    local appFullscreen = window.fullscreen_client == 2
    if appFullscreen and workspace == HOME_WORKSPACE then set_app_fullscreen(address, false) end
    hl.dispatch(hl.dsp.window.move({ workspace = workspace, window = "address:" .. address }))
    if appFullscreen and workspace ~= HOME_WORKSPACE then set_app_fullscreen(address, true) end
end

-- ALT+SHIFT+number
local function move_active_window(workspace)
    local window = hl.get_active_window()
    if window then move_window(window.address, workspace) end
end

-- ALT+RETURN: home -> own workspace, own workspace -> home.
local function toggle_own_workspace()
    local window = hl.get_active_window()
    if not window or not window.workspace or window.workspace.special then return end
    if window.workspace.id == HOME_WORKSPACE then
        move_window(window.address, first_free_workspace())
    else
        move_window(window.address, HOME_WORKSPACE)
    end
end

-- An app wants fullscreen. Two ways this shows up:
--  - window.fullscreen == 2: Hyprland made it really fullscreen (over the bars)
--  - fullscreen_client == 2 on home: only the app's flag changed. That happens
--    once fullscreen_state below has been used on a window: Hyprland stops
--    syncing the two, and fires window.update_rules instead of window.fullscreen
local function wants_fullscreen(window)
    if not window or not window.workspace or window.workspace.special then return false end
    return window.fullscreen == 2
        or (window.fullscreen_client == 2 and window.workspace.id == HOME_WORKSPACE)
end

local function handle_app_fullscreen(address)
    pendingChecks[address] = nil
    local window = hl.get_window("address:" .. address)
    if not wants_fullscreen(window) then return end
    -- Fake fullscreen: the app stays fullscreen, the window stays between the bars.
    -- (Set after the move: moving clears the app's flag.)
    if window.workspace.id == HOME_WORKSPACE then
        hl.dispatch(hl.dsp.window.move({ workspace = first_free_workspace(), window = "address:" .. address }))
    end
    set_app_fullscreen(address, true)
end

local function on_window_changed(window)
    if not wants_fullscreen(window) then return end
    local address = window.address
    -- Act just after the event, not inside it.
    pendingChecks[address] = hl.timer(function() handle_app_fullscreen(address) end, { timeout = 50, type = "oneshot" })
end

hl.on("window.fullscreen", on_window_changed)
hl.on("window.update_rules", on_window_changed)

-- "Smart gaps" / "No gaps when only" -- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({ name = "no-gaps-wtv1", match = { float = false, workspace = "w[tv1]" }, border_size = 0, rounding = 0 })
-- hl.window_rule({ name = "no-gaps-f1",   match = { float = false, workspace = "f[1]" },   border_size = 0, rounding = 0 })


-----------------
---- LAYOUTS ----
-----------------

hl.config({
    dwindle = {
        preserve_split = true,
    },
    master = {
        new_status = "master",
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- Example per-device config, see https://wiki.hypr.land/configuring/core/devices/
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- LOCK SCREEN ----
---------------------

hl.config({
    misc = {
        -- If the lock screen (quickshell) crashes, the screen stays locked
        -- (red screen). This lets a restarted quickshell take the lock over
        -- and unlock; see "Lock screen" in the README.
        allow_session_lock_restore = true,
    },
})


---------------------
---- KEYBINDINGS ----
---------------------

-- See https://wiki.hypr.land/configuring/core/binds/
local mainMod = "ALT"

hl.bind(mainMod .. " + T",     hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q",     hl.dsp.window.close())
hl.bind(mainMod .. " + M",     hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E",     hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V",     hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("pkill " .. menu .. "; " .. menu .. " -show drun"))
hl.bind(mainMod .. " + P",     hl.dsp.window.pseudo())
-- Focus mode: hide/show both quickshell bars (same keys turn it off again).
-- Not plain ALT+F: that is "forward word" in terminals/readline.
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.exec_cmd("qs ipc call focus toggle"))
-- Lock screen (quickshell/Lock/Lock.qml)
hl.bind("SUPER + L", hl.dsp.exec_cmd("qs ipc call lock lock"))
-- Own workspace: move the window off home to an empty workspace where it fills
-- the space between the bars; again to bring it back (see FULLSCREEN WORKSPACES).
hl.bind(mainMod .. " + RETURN", toggle_own_workspace)
-- hl.bind(mainMod .. " + J",  hl.dsp.layout("togglesplit")) -- dwindle only

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, function() move_active_window(i) end)
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

hl.window_rule({
    -- Ignore maximize requests from all apps.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})


---------------------
---- LAYER RULES ----
---------------------

-- Both quickshell bars. ignore_alpha keeps blur off their fully transparent
-- background, so only the area behind the pills is blurred (not a full-width strip).
hl.layer_rule({
    name         = "quickshell_blur",
    match        = { namespace = "^(status_bar_window|workspace_bar_window)$" },
    blur         = true,
    ignore_alpha = 0.1,
})
