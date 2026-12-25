{
  host,
  lib,
  pkgs,
  ...
}:
# fluff: от батареи — профиль power-saver, от розетки — balanced.
#
# Профиль меняется только при старте сеанса и при подключении/отключении зарядки: профиль,
# выбранный руками в меню, служба не трогает до следующей смены питания.
#
# Частоту экрана служба не меняет: в простое 60 Гц — 10,19 Вт, 144 Гц — 10,34 Вт (25.12.2026),
# разница в пределах шума. Экран всегда 144 Гц из monitors.lua (nwg-displays).
#
# Профиль — через power-profiles-daemon, а не автосменой asusd: оба пишут platform_profile и EPP
# и перебивали бы друг друга (автосмену в asusd выключает preStart ppd в hosts/fluff/default.nix).
#
# Служба отдельная, ни от чего в сеансе не зависит: упала — сеанс работает как обычно,
# systemd перезапустит её через 5 с. После перезапуска профиль не сбрасывается, если питание
# не менялось (последнее состояние — в $XDG_RUNTIME_DIR, у каждого запуска Hyprland свой файл).
let
  power-source = pkgs.writeShellApplication {
    name = "power-source";
    runtimeInputs = with pkgs; [
      systemd # busctl
      glib # gdbus
      power-profiles-daemon # powerprofilesctl
      coreutils
    ];
    text = ''
      state_file="$XDG_RUNTIME_DIR/power-source-$HYPRLAND_INSTANCE_SIGNATURE"

      # «battery» или «ac» — по свойству OnBattery службы UPower
      power() {
        if [ "$(busctl --system get-property org.freedesktop.UPower /org/freedesktop/UPower \
                org.freedesktop.UPower OnBattery)" = "b true" ]; then
          echo battery
        else
          echo ac
        fi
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

      # Смена питания (или первый запуск в этом сеансе Hyprland) — профиль по питанию.
      apply_power() {
        local now
        now=$(power)
        if [ "$(cat "$state_file" 2>/dev/null)" != "$now" ]; then
          echo "питание: $now"
          set_profile "$now"
          echo "$now" > "$state_file"
        fi
      }

      apply_power

      # UPower: PropertiesChanged приходит и на заряд, и на время работы — питание сверяем сами.
      gdbus monitor --system --dest org.freedesktop.UPower --object-path /org/freedesktop/UPower |
        while read -r line; do
          case "$line" in
            *OnBattery*) apply_power ;;
          esac
        done
      # наблюдение закончилось (UPower перезапустился) — выходим с ошибкой, systemd перезапустит
      exit 1
    '';
  };
in
lib.mkIf (host == "fluff") {
  systemd.user.services.power-source = {
    Unit = {
      Description = "Профиль питания по батарее и розетке";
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
