#!/usr/bin/env bash

set -eu

display="${DDCUTIL_DISPLAY:-1}"
signal=10

read_brightness() {
    local response current

    # Brief output format: VCP 10 C <current_value> <max_value>
    response=$(ddcutil --display "$display" getvcp 10 --brief 2>/dev/null) || return 1
    [[ $response =~ ^VCP[[:blank:]]+10[[:blank:]]+C(ND)?[[:blank:]]+([0-9]{1,5})[[:blank:]]+([0-9]{1,5})[[:blank:]]*$ ]] || return 1
    current=$(( 10#${BASH_REMATCH[2]} ))
    max=$(( 10#${BASH_REMATCH[3]} ))
    (( max > 0 && current <= max )) || return 1
    pct=$(( current * 100 / max ))
}

# Helper to avoid repetitive ddcutil calls when sliding
set_brightness() {
    # $1: percentage, $2: max_value
    target=$(( ($1 * $2 + 50) / 100 ))
    ddcutil --display "$display" setvcp 10 "$target" --noverify >/dev/null 2>&1
    pkill -RTMIN+"$signal" waybar 2>/dev/null || true
}

case "${1:-status}" in
    status)
        if read_brightness; then
            printf '{"text":"%s%%","tooltip":"Brightness: %s%%","percentage":%s}\n' "$pct" "$pct" "$pct"
        else
            printf '{"text":"⚠","alt":"unavailable","tooltip":"Monitor brightness unavailable. Could not read it over DDC/CI.","class":"unavailable"}\n'
        fi
        ;;
    popup)
        read_brightness || exit 0

        while read -r val; do
            # Drain buffered values so we only apply the latest one.
            # read -t 0 only checks availability without consuming; use a small
            # positive timeout so the read actually drains the data.
            while read -r -t 0.1 next; do val="$next"; done
            set_brightness "$val" "$max"
        done < <(yad --scale --value="$pct" --min-value=1 --max-value=100 \
            --step=5 --print-partial --hide-value --close-on-unfocus --no-buttons --title='monitor_brightness_slider')
        ;;
esac
