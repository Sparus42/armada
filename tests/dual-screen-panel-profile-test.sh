#!/usr/bin/env bash

# The bottom gamescope runs with the same GAMESCOPE_INTERNAL_DEVICE_ID as the
# top one, so on dual-screen devices every panel profile that names the device
# id must also name the connector it is for. Otherwise the bottom panel
# inherits the top panel's colorimetry and HDR capability.

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
DEVICES="$ROOT/system_files/usr/lib/armada/devices"
SCRIPTS="$ROOT/system_files/usr/share/gamescope/scripts/10-armada"
BOTTOM_GAMESCOPE="$ROOT/system_files/usr/libexec/armada/bottom-gamescope"

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

grep -Fxq 'export GAMESCOPE_INTERNAL_DEVICE_ID="${ARMADA_DEVICE_ID:-}"' "$BOTTOM_GAMESCOPE" ||
    fail 'bottom-gamescope does not export the device id for panel profiles'

for conf in "$DEVICES"/*.conf; do
    device=$(sed -n 's/^ARMADA_DEVICE_ID=//p' "$conf")
    secondary=$(sed -n 's/^ARMADA_SECONDARY_CONNECTOR=//p' "$conf")
    primary=$(sed -n 's/^ARMADA_PRIMARY_CONNECTOR=//p' "$conf")
    [[ -n "$device" && -n "$secondary" ]] || continue
    while IFS= read -r line; do
        [[ "$line" =~ display\.connector\ ==\ \"(DSI-[0-9]+)\" ]] ||
            fail "$device: panel profile match without a connector check: $line"
        connector=${BASH_REMATCH[1]}
        [[ "$connector" == "$primary" || "$connector" == "$secondary" ]] ||
            fail "$device: panel profile matches unknown connector $connector"
    done < <(grep -hF "display.device_id == \"$device\"" "$SCRIPTS"/*.lua)
done

# AYN Thor: the ICNA3520 profile is the top panel's, the bottom has its own SDR
# profile with a white point matched to the top panel.
grep -Fq 'display.device_id == "ayn-thor" and display.connector == "DSI-2"' \
    "$SCRIPTS/ayn.icna3520.oled.lua" || fail 'ICNA3520 profile is not limited to the Thor top panel'
grep -Fq 'display.device_id == "ayn-odin-3"' "$SCRIPTS/ayn.icna3520.oled.lua" ||
    fail 'ICNA3520 profile no longer matches the Odin 3'
bottom="$SCRIPTS/ayn.thor-bottom.oled.lua"
grep -Fq 'display.device_id == "ayn-thor" and display.connector == "DSI-1"' "$bottom" ||
    fail 'Thor bottom profile does not match DSI-1'
grep -Fq 'supported = false' "$bottom" || fail 'Thor bottom profile advertises HDR'
grep -Fq 'w = { x = 0.3127, y = 0.3290 }' "$bottom" &&
    fail 'Thor bottom profile still assumes a D65 white point'

printf 'Dual-screen panel profile test passed\n'
