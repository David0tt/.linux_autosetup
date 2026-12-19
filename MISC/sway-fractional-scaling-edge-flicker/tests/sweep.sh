set -eu
export XDG_RUNTIME_DIR="$PWD" WLR_BACKENDS=headless WLR_RENDERER=${1:-pixman} WLR_HEADLESS_OUTPUTS=1
unset SWAYSOCK WAYLAND_DISPLAY DISPLAY
printf 'xwayland disable\noutput * mode 2560x1440 bg #cc2222 solid_color\n' > config
sway -c "$PWD/config" >log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
sleep .5
export SWAYSOCK=$(ls "$PWD"/sway-ipc.*.$pid.sock) WAYLAND_DISPLAY=$(ls wayland-* | grep -v lock | head -1)
python ../sweep.py > results.csv
