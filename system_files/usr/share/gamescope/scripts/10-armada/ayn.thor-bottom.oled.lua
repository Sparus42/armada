-- AYN Thor bottom display (DSI-1, CH13726A controller). It exposes no EDID,
-- so gamescope synthesizes one; the bottom gamescope identifies it through
-- GAMESCOPE_INTERNAL_DEVICE_ID and the connector. Primaries are nominal
-- DCI-P3 like the top panel (not measured). The white point was matched by
-- eye to the top panel on a Thor (no colorimeter): with D65 the bottom screen
-- looks cooler/greener than the top at every brightness. It is the panel's
-- apparent white relative to the top's profile, not a measured value, so
-- color temperature and Night Mode then look the same on both screens. SDR only.
gamescope.config.known_displays.armada_ayn_thor_bottom_oled = {
    pretty_name = "AYN Thor bottom OLED",
    colorimetry = {
        r = { x = 0.6800, y = 0.3200 },
        g = { x = 0.2650, y = 0.6900 },
        b = { x = 0.1500, y = 0.0600 },
        w = { x = 0.3055, y = 0.3432 },
    },
    hdr = {
        supported = false,
        force_enabled = false,
        eotf = gamescope.eotf.gamma22,
    },
    matches = function(display)
        if display.device_id == "ayn-thor" and display.connector == "DSI-1"
            and display.internal and not display.has_edid then
            return 6000
        end
        return -1
    end,
}
