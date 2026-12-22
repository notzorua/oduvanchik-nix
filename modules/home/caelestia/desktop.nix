{ config, host, lib, pkgs, ... }:
let
  wallpapers = ../../../wallpapers;
  images = lib.filterAttrs
    (name: kind: kind == "regular" && builtins.match ".*[.](jpg|jpeg|png|webp)" name != null)
    (builtins.readDir wallpapers);
  scheme = import ./lib/scheme.nix;
  palette = import ./lib/palette.nix { inherit lib; };
  # Border, group and shadow colours (variables.lua, group.lua) come from the fixed scheme.
  schemeLua = pkgs.writeText "wahrwelt-scheme.lua" ''
    return {
    ${lib.concatStrings (lib.mapAttrsToList (name: value: "\t${name} = \"${value}\",\n") palette)}}
  '';
  wahrweltHypr = pkgs.runCommand "wahrwelt-hypr" { } ''
    cp -r ${./hypr} $out
    chmod u+w $out
    cp ${schemeLua} $out/scheme.lua
  '';
  defaultWallpaper = "wallpaper_jellyfish_separate_4k.jpg";
  startShell = pkgs.writeShellScript "start-caelestia" ''
    export QT_QPA_PLATFORMTHEME=qt6ct QS_ICON_THEME=Papirus-Dark
    unset QT_STYLE_OVERRIDE
    cli=${config.programs.caelestia.cli.package}/bin/caelestia
    state="''${XDG_STATE_HOME:-$HOME/.local/state}/caelestia"
    walls="$HOME/Pictures/Wallpapers"

    # The scheme is fixed in lib/scheme.nix: a scheme picked at runtime lasts until the next start.
    current=$(${pkgs.jq}/bin/jq -r '[.name, .flavour, .mode] | join("/")' "$state/scheme.json" 2>/dev/null || true)
    if [[ "$current" != ${lib.escapeShellArg "${scheme.name}/${scheme.flavour}/${scheme.mode}"} ]]; then
      "$cli" scheme set -n ${scheme.name} -f ${scheme.flavour} -m ${scheme.mode}
    fi

    # path.txt must point into ~/Pictures/Wallpapers, not /nix/store: store paths die with
    # garbage collection. Older CLI builds resolved home-manager symlinks; map them back by name.
    wall=$(cat "$state/wallpaper/path.txt" 2>/dev/null || true)
    if [[ "$wall" == /nix/store/* ]]; then
      name=''${wall##*/}
      name=''${name#*-}
      name=''${name#hm_}
      wall=""
      for candidate in "$walls"/*; do
        base=''${candidate##*/}
        if [[ "$base" == "$name" || "''${base// /}" == "$name" ]]; then
          wall=$candidate
          break
        fi
      done
      "$cli" wallpaper -f "''${wall:-$walls/${defaultWallpaper}}"
    elif [[ ! -r "$wall" ]]; then
      "$cli" wallpaper -f "$walls/${defaultWallpaper}"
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

  # One link to the whole directory, as before: switching to per-file links (recursive)
  # would make home-manager's checkLinkTargets see files behind the old directory link.
  xdg.configFile."hypr/wahrwelt".source = wahrweltHypr;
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
