{
  host,
  lib,
  pkgs,
  osConfig,
  ...
}:
# fluff: от батареи — профиль power-saver и экран ноутбука 60 Гц, от розетки — balanced и 144 Гц.
#
# Профиль меняется только при старте сеанса и при подключении/отключении зарядки: профиль,
# выбранный руками в меню, служба не трогает до следующей смены питания. На configreloaded
# (Hyprland перечитал конфиг, и monitors.lua от nwg-displays вернул 144 Гц) — только частота.
# Трогает только eDP-1: внешний монитор не меняется, выключенный eDP-1 (крышка закрыта) пропускается.
#
# Профиль — через power-profiles-daemon, а не автосменой asusd: оба пишут platform_profile и EPP
# и перебивали бы друг друга (автосмену в asusd выключает preStart ppd в hosts/fluff/default.nix).
#
# Служба отдельная, ни от чего в сеансе не зависит: упала — сеанс работает как обычно,
# systemd перезапустит её через 5 с. После перезапуска профиль не сбрасывается, если питание
# не менялось (последнее состояние — в $XDG_RUNTIME_DIR, у каждого запуска Hyprland свой файл).
#
# hl.monitor через «hyprctl eval» не вызывает configreloaded (проверено 25.12.2026) — петли нет.
let
  hyprctl = lib.getExe' osConfig.programs.hyprland.package "hyprctl";

  power-source = pkgs.writeShellApplication {
    name = "power-source";
    runtimeInputs = with pkgs; [
      systemd # busctl
      glib # gdbus
      power-profiles-daemon # powerprofilesctl
      socat
      jq
      coreutils
    ];
    text = ''
      output=eDP-1
      state_file="$XDG_RUNTIME_DIR/power-source-$HYPRLAND_INSTANCE_SIGNATURE"
      socket="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

      # «battery» или «ac» — по свойству OnBattery службы UPower
      power() {
        if [ "$(busctl --system get-property org.freedesktop.UPower /org/freedesktop/UPower \
                org.freedesktop.UPower OnBattery)" = "b true" ]; then
          echo battery
        else
          echo ac
        fi
      }

      # Частота eDP-1: разрешение, положение, масштаб и VRR — как сейчас, меняется только Гц.
      set_rate() {
        local hz info mode
        if [ "$1" = battery ]; then hz=60; else hz=144; fi
        info=$(${hyprctl} monitors -j | jq -c --arg o "$output" '.[] | select(.name == $o)')
        if [ -z "$info" ]; then
          echo "$output выключен или не найден — частоту не трогаю"
          return 0
        fi
        mode=$(jq -r '"\(.width)x\(.height)"' <<<"$info")
        if ! jq -e --arg m "$mode@$hz" 'any(.availableModes[]; startswith($m))' <<<"$info" >/dev/null; then
          echo "у $output нет режима $mode@$hz — частоту не трогаю"
          return 0
        fi
        if jq -e --argjson hz "$hz" '(.refreshRate | round) == $hz' <<<"$info" >/dev/null; then
          return 0
        fi
        ${hyprctl} eval "$(jq -r --arg o "$output" --arg m "$mode@$hz" \
          '"hl.monitor({ output = \"\($o)\", mode = \"\($m)\", position = \"\(.x)x\(.y)\", scale = \(.scale), vrr = \(if .vrr then 1 else 0 end) })"' \
          <<<"$info")" >/dev/null || { echo "hyprctl eval не сработал"; return 0; }
        echo "$output: $mode@$hz"
      }

      set_profile() {
        local profile
        if [ "$1" = battery ]; then profile=power-saver; else profile=balanced; fi
        if powerprofilesctl set "$profile"; then
          echo "профиль: $profile"
        else
          echo "не удалось поставить профиль $profile"
        fi
      }

      # Смена питания (или первый запуск в этом сеансе Hyprland): профиль и частота.
      apply_power() {
        local now
        now=$(power)
        if [ "$(cat "$state_file" 2>/dev/null)" != "$now" ]; then
          echo "питание: $now"
          set_profile "$now"
          echo "$now" > "$state_file"
        fi
        set_rate "$now"
      }

      apply_power

      # UPower: PropertiesChanged приходит и на заряд, и на время работы — питание сверяем сами.
      watch_power() {
        gdbus monitor --system --dest org.freedesktop.UPower --object-path /org/freedesktop/UPower |
          while read -r line; do
            case "$line" in
              *OnBattery*) apply_power ;;
            esac
          done
      }

      # Hyprland перечитал конфиг: monitors.lua вернул свою частоту — ставим частоту по питанию.
      watch_hyprland() {
        socat -U - "UNIX-CONNECT:$socket" |
          while read -r line; do
            case "$line" in
              configreloaded*) set_rate "$(power)" ;;
            esac
          done
      }

      watch_power &
      watch_hyprland &
      # любой из двух закончился (UPower или Hyprland ушёл) — выходим с ошибкой, systemd перезапустит
      wait -n
      exit 1
    '';
  };
in
lib.mkIf (host == "fluff") {
  systemd.user.services.power-source = {
    Unit = {
      Description = "Профиль питания и частота экрана ноутбука по батарее и розетке";
      PartOf = [ "hyprland-session.target" ];
      After = [ "hyprland-session.target" ];
      # не больше 5 перезапусков за минуту: если что-то сломано, служба остановится, сеанс — нет
      StartLimitIntervalSec = 60;
      StartLimitBurst = 5;
    };
    Service = {
      ExecStart = lib.getExe power-source;
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "hyprland-session.target" ];
  };
}
