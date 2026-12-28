#!/usr/bin/env bash
set -euo pipefail

# To freeze the screen during selection, install hyprpicker and uncomment this block.
# if command -v hyprpicker >/dev/null; then
#     hyprpicker -r -z >/dev/null &
#     freeze_pid=$!
#     trap 'kill "$freeze_pid" 2>/dev/null || true' EXIT
#     sleep 0.2
# fi

region=$(slurp) || exit 0
text=$(grim -g "$region" -t ppm - | tesseract stdin stdout -l eng+deu quiet)

if [[ $text =~ [^[:space:]] ]]; then
    printf '%s' "$text" | wl-copy
    notify-send --app-name=OCR --expire-time=1500 "OCR: Text copied to clipboard"
fi
