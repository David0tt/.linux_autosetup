set -eu
export XDG_RUNTIME_DIR="$PWD" WLR_BACKENDS=headless WLR_RENDERER=${1:-pixman} WLR_HEADLESS_OUTPUTS=1
unset SWAYSOCK WAYLAND_DISPLAY DISPLAY
printf 'xwayland disable\noutput * mode 2560x1440 bg #ff8800 solid_color\n' > config
sway -c "$PWD/config" >log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
sleep .5
export SWAYSOCK=$(ls "$PWD"/sway-ipc.*.$pid.sock) WAYLAND_DISPLAY=$(ls wayland-* | grep -v lock | head -1)
for s in 1 1.4 1.403508772 1.403508 1.25 1.333333 1.5 1.6 2; do
swaymsg output HEADLESS-1 scale "$s" >/dev/null
sleep .2
echo -n "$s "
swaymsg -rt get_outputs | jq -c '.[0]|[.scale,.rect.width,.rect.height,.scale_filter]'
grim -s 1 -t ppm -o HEADLESS-1 - | python -c 'import sys; f=sys.stdin.buffer;print(f.readline(),f.readline(),f.readline());b=f.read();print([b[i:i+3].hex() for i in [0,2558*3,2559*3,len(b)-7680,len(b)-3]])'
done
