-- Hyprland config for the login screen only (greetd runs it as the "greeter"
-- user; see greeter/config.toml). It shows greeter/shell.qml and exits when
-- that is done, after which greetd starts your own session.

-- Same monitor setup as hypr/hyprland.lua: the ViewSonic XG2405 rule must come
-- after the HDMI-A-1 rule.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({
    output   = "desc:ViewSonic Corporation XG2405 W9Q221340383",
    mode     = "1920x1080@144",
    position = "auto",
    scale    = 1,
})

hl.config({
    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
    },
    ecosystem = {
        no_update_news   = true,
        no_donation_nag  = true,
    },
    animations = { enabled = false },
    input = { kb_layout = "us" },
})

hl.env("XCURSOR_SIZE", "24")

hl.on("hyprland.start", function()
    -- The greeter user's home is "/", so give quickshell somewhere to write.
    hl.exec_cmd(
        "export XDG_CACHE_HOME=\"$XDG_RUNTIME_DIR/cache\" XDG_STATE_HOME=\"$XDG_RUNTIME_DIR/state\"; "
        .. "quickshell -p /etc/greetd/greeter/shell.qml; "
        .. "hyprctl dispatch 'hl.dsp.exit()'"
    )
end)
