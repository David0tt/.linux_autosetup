set -eu
export XDG_RUNTIME_DIR="$PWD" WLR_BACKENDS=headless WLR_RENDERER=${1:-pixman} WLR_HEADLESS_OUTPUTS=1
unset SWAYSOCK WAYLAND_DISPLAY DISPLAY
printf 'xwayland disable\noutput * mode 2560x1440 bg #ff8800 solid_color\n' > config
sway -c "$PWD/config" >log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
sleep .5
export SWAYSOCK=$(ls "$PWD"/sway-ipc.*.$pid.sock) WAYLAND_DISPLAY=$(ls wayland-* | grep -v lock | head -1)
for s in 1.4 1.333333 1.4 1.5; do
swaymsg output HEADLESS-1 scale "$s" >/dev/null
sleep .25
echo "$1 $s"
for color in 2299cc ff8800; do
swaymsg output HEADLESS-1 bg "#$color" solid_color >/dev/null
sleep .3
python raw.py
done
done
