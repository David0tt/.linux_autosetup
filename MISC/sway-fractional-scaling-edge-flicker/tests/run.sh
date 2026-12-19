#!/usr/bin/env bash
# Keep the original scripts' relative paths and isolate their generated files.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
mode=${1:-replay}
case "$mode" in
    replay|sweep|test|native|raw|color) ;;
    *) echo "Usage: $0 [replay|sweep|test|native|raw|color]" >&2; exit 2 ;;
esac
unset PYTHONOPTIMIZE
work=$(mktemp -d /tmp/sway-scale.XXXXXXXX)
echo "Working directory: $work"
cd "$work"
if [[ $mode == replay || $mode == sweep ]]; then
    cp "$here/sweep.py" .
    for renderer in pixman vulkan; do
        mkdir -m 700 "$renderer"
        if [[ $mode == replay ]]; then
            cp "$here/measurements/$renderer.csv" "$renderer/results.csv"
        else
            echo "Running $renderer"
            (cd "$renderer" && bash "$here/sweep.sh" "$renderer")
        fi
    done
    python3 "$here/analyze.py"
    python3 "$here/report.py"
    echo "Generated $work/sway-scale-results.csv"
    if [[ $mode == replay ]]; then
        cmp "$here/../sway-scale-results.csv" sway-scale-results.csv
        echo "Rebuilt CSV matches the published CSV byte for byte."
    fi
else
    cp "$here/exploratory/"*.py .
    bash "$here/exploratory/$mode.sh" "${2:-pixman}"
fi
