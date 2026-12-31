set -eu
screen=/sys/class/backlight/amdgpu_bl2
keyboard=/sys/class/leds/asus::kbd_backlight
limit=/sys/class/power_supply/BAT1/charge_control_end_threshold

level() {
    local value
    if read -r value < "$1" 2>/dev/null && [[ $value =~ ^[0-9]+$ ]]; then
        echo "$value"
    else
        echo -1
    fi
}

percent() {
    local n max
    n=$(level "$screen/brightness")
    max=$(level "$screen/max_brightness")
    if (( n < 0 || max < 1 )); then echo -1; else echo $(( (n*100+max/2)/max )); fi
}

case "$1" in
    read) ;;
    screen|keys|screenStep|keysStep)
        [[ $2 =~ ^-?[0-9]+$ ]] || exit 2
        n=$2
        if [[ $1 == *Step ]]; then
            if [[ $1 == screenStep ]]; then base=$(percent); else base=$(level "$keyboard/brightness"); fi
            (( base >= 0 )) || exit 1
            n=$((base+n))
        fi
        if [[ $1 == screen* ]]; then
            n=$(( n < 5 ? 5 : n > 100 ? 100 : n ))
            brightnessctl -q -d amdgpu_bl2 set "$n%"
        else
            n=$(( n < 0 ? 0 : n > 3 ? 3 : n ))
            brightnessctl -q -d 'asus::kbd_backlight' set "$n"
        fi
        ;;
    charge)
        case "$2" in
            80|90|100) asusctl battery limit "$2" >&2
                      [[ $(level "$limit") == "$2" ]] || exit 1 ;;
            *) exit 2 ;;
        esac ;;
    *) exit 2 ;;
esac
echo "$(percent) $(level "$keyboard/brightness") $(level "$limit")"
