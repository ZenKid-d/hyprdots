-- Local override, loaded after modules/look.lua.
-- X11 surfaces are shown pixel-for-pixel instead of being magnified from 1x
-- to the monitor's 1.25. They become sharp, but their UI is drawn at 1x:
-- Qt is told the real factor in custom/env.lua; games choose a native
-- resolution; GTK X11 apps may still need a per-app GDK_SCALE.
hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})
