-- Local override, loaded after modules/env.lua.
-- With xwayland.force_zero_scaling on, Qt X11 apps must render at the
-- monitor's factor themselves. PassThrough keeps Qt 5 from rounding 1.25
-- to 1; the auto/highdpi switches are off so the factor is not applied twice.
hl.env("QT_SCALE_FACTOR", "1.25")
hl.env("QT_SCALE_FACTOR_ROUNDING_POLICY", "PassThrough")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "0")
hl.env("QT_ENABLE_HIGHDPI_SCALING", "0")
