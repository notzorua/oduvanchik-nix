{ pkgs, useCaelestia, ... }:
let
  scriptDir = ./scripts;
  scriptEntries = builtins.readDir scriptDir;

  regularFiles = builtins.filter (name: scriptEntries.${name} == "regular") (
    builtins.attrNames scriptEntries
  );

  shellScripts = builtins.filter (
    name: builtins.match ".*\\.sh$" name != null
  ) regularFiles;

  mkScript = name: {
    name = name;
    value = pkgs.writeScriptBin (builtins.replaceStrings [ ".sh" ] [ "" ] name) (
      if useCaelestia && name == "toggle-mic.sh" then
        ''
          #!${pkgs.runtimeShell}
          wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle || exit $?
          if [[ -e /sys/class/leds/platform::micmute ]]; then
            muted=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -c MUTED)
            brightnessctl -d platform::micmute set "$muted"
          fi
        ''
      else builtins.readFile (scriptDir + "/${name}")
    );
  };

  scriptsSet = builtins.listToAttrs (map mkScript shellScripts);
  scripts = builtins.attrValues scriptsSet;
in
{
  home.packages = scripts;
}
