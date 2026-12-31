{
  config,
  inputs,
  host,
  pkgs,
  lib,
  ...
}:

let
  dotfilesLib = import ./lib/dotfiles.nix { inherit pkgs; };
  trans = import ./lib/transparency-defaults.nix;
  shellSeed = import ./lib/shell-seed.nix { inherit lib dotfilesLib; };
  packages = import ./patches/package.nix {
    inherit inputs;
    prev = pkgs;
    system = pkgs.stdenv.hostPlatform.system;
  };
  shellDefaults = builtins.fromJSON (builtins.readFile ./default-settings.json);
  shellSettings = lib.recursiveUpdate shellDefaults config.caelestiaShellSettings;
  shellJson = pkgs.writeText "caelestia-shell.json" (builtins.toJSON shellSettings);
  # In v2.5.0 lock.enabled only hides the UI. IdleMonitors still grabs
  # the session on logind's Lock signal, racing this host's Hyprlock.
  fluffLight = pkgs.writeShellScript "fluff-light" (
    "export PATH=${lib.makeBinPath [ pkgs.brightnessctl pkgs.asusctl ]}:$PATH\n"
    + builtins.readFile ./patches/fluff-light.sh
  );
  caelestiaPackage = packages.shell.overrideAttrs (old: {
    patches = (old.patches or []) ++ [
      ./external-lock.patch
      # Bar popouts (status icons, tray menus) open on left click instead of hover.
      ./patches/bar-click-popouts.patch
    ] ++ lib.optional (host == "fluff") ./patches/brightness-control.patch;
    postPatch = (old.postPatch or "") + lib.optionalString (host == "fluff") ''
      substituteInPlace modules/bar/popouts/PopoutState.qml \
        --replace-fail '__FLUFF_LIGHT__' '${fluffLight}'
    '' + lib.optionalString config.caelestiaWindowSwitcher.enable ''
      mkdir -p modules/windowswitcher
      cp ${./window-switcher/WindowSwitcher.qml} modules/windowswitcher/WindowSwitcher.qml
      substituteInPlace shell.qml \
        --replace-fail 'import "modules/drawers"' 'import "modules/drawers"
      import "modules/windowswitcher"' \
        --replace-fail '    Shortcuts {}' '    Shortcuts {}
          WindowSwitcher {}'
    '';
  });
  caelestiaCliPackage = packages.cli;
in
{
  imports = [
    inputs.caelestia-shell.homeManagerModules.default
    ./desktop.nix
    ./appearance.nix
    ./background.nix
    ./bar.nix
    ./general.nix
    ./launcher.nix
    ./services.nix
    ./session.nix
    ./utilities.nix
  ];

  options.caelestiaWindowSwitcher.enable = lib.mkOption {
    type = lib.types.bool;
    default = host == "stem";
    description = "Use the Caelestia Alt+Tab carousel in place of the Rofi window switcher.";
  };

  options.caelestiaShellSettings = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = { };
    description = "Aggregated settings tree merged from slice modules and seeded into ~/.config/caelestia/shell.json.";
  };

  config = {
    programs.caelestia = {
      enable = true;
      package = caelestiaPackage;

      systemd = {
        enable = false;
        target = "graphical-session.target";
        environment = [ ];
      };

      cli = {
        enable = true;
        package = caelestiaCliPackage;
        # CLI defaults to applying its palette to open terminals and other apps.
        settings.theme = lib.genAttrs [
          "enableTerm" "enableHypr" "enableDiscord" "enableSpicetify"
          "enablePandora" "enableBtop" "enableNvtop" "enableHtop" "enableGtk"
          "enableQt" "enableWarp" "enableChromium" "enableZed" "enableCava"
        ] (_: false);
      };
    };

    home = {
      activation = {
        caelestiaSeedShellJson = shellSeed.mkSeedActivation {
          dirs = [ "$HOME/.config/caelestia" ];
          body = ''
            seed_json_object "$HOME/.config/caelestia/shell.json" "${shellJson}" "" '
                .bar //= {} |
                if .bar.status? then .bar |= del(.status) else . end |
                if .bar.excludedScreens? then .bar.excludedScreens |= map(select(. != "")) else . end |
                .general //= {} |
                .general.logo = "${config.caelestiaShellSettings.general.logo}" |
                if .general.apps.terminal == ["foot"] then .general.apps.terminal = $terminal else . end |
                .appearance //= {} |
                .appearance.transparency //= {} |
                ${dotfilesLib.mkBoolDefault ".appearance.transparency.enabled" config.caelestiaShellSettings.appearance.transparency.enabled} |
                ${dotfilesLib.mkOpacityDefault trans ".appearance.transparency.base"} |
                .appearance.transparency.layers //= ${toString trans.content} |
                .background //= {} |
                .background.desktopClock //= {} |
                .background.desktopClock.shadow //= {} |
                ${dotfilesLib.mkOpacityDefault trans ".background.desktopClock.shadow.opacity"} |
                .background.desktopClock.background //= {} |
                ${dotfilesLib.mkOpacityDefault trans ".background.desktopClock.background.opacity"}
            ' --argjson terminal ${lib.escapeShellArg (builtins.toJSON config.caelestiaShellSettings.general.apps.terminal)}
          '';
        };
      };

      packages = [
        inputs.quickshell.packages.${pkgs.stdenv.hostPlatform.system}.default
        # caelestia-shell uses xmllint to resolve XKB layout descriptions.
        pkgs.libxml2
      ];
    };
  };
}
