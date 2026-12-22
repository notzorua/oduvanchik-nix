{ config, host, lib, pkgs, ... }:
let
  wallpapers = ../../../wallpapers;
  images = lib.filterAttrs
    (name: kind: kind == "regular" && builtins.match ".*[.](jpg|jpeg|png|webp)" name != null)
    (builtins.readDir wallpapers);
  startShell = pkgs.writeShellScript "start-caelestia" ''
    export QT_QPA_PLATFORMTHEME=qt6ct QS_ICON_THEME=Papirus-Dark
    unset QT_STYLE_OVERRIDE
    cli=${config.programs.caelestia.cli.package}/bin/caelestia
    state="''${XDG_STATE_HOME:-$HOME/.local/state}/caelestia"
    if [[ ! -s "$state/scheme.json" ]]; then
      "$cli" scheme set -n dynamic -v rainbow
    fi
    if [[ ! -r "$(cat "$state/wallpaper/path.txt" 2>/dev/null)" ]]; then
      "$cli" wallpaper -f "$HOME/Pictures/Wallpapers/wallpaper_jellyfish_separate_4k.jpg"
    fi
    exec ${config.programs.caelestia.package}/bin/caelestia-shell -d
  '';
in {
  home.file = lib.mapAttrs' (name: _: lib.nameValuePair "Pictures/Wallpapers/${name}" {
    source = wallpapers + "/${name}";
  }) images;
  home.packages = with pkgs; [
    rubik material-symbols brightnessctl fuzzel qt6Packages.qt6ct
  ];
  services.cliphist.enable = true;

  xdg.configFile."hypr/wahrwelt".source = ./hypr;
  wayland.windowManager.hyprland.extraLuaFiles.caelestia.content = ''
    require("wahrwelt.appearance")
    require("wahrwelt.keys")(${if host == "fluff" then
      builtins.toJSON "${lib.getExe pkgs.brightnessctl} -c backlight -d 'amdgpu_bl*'"
      else "nil"})
    hl.on("hyprland.start", function()
      hl.exec_cmd("${startShell}")
      hl.exec_cmd("${config.programs.caelestia.cli.package}/bin/caelestia resizer -d")
    end)
  '' + lib.optionalString config.caelestiaWindowSwitcher.enable (builtins.readFile ./window-switcher/keys.lua);
}
