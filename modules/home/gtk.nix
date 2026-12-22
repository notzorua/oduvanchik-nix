{ lib, pkgs, roseFrost, ... }:
let
  # Name checked against the built package (share/themes).
  gtk-theme-name = "Colloid-Purple-Dark";
  gtk-theme = pkgs.colloid-gtk-theme.override {
    colorVariants = [ "dark" ];
    themeVariants = [ "purple" ];
    tweaks = [
      "rimless"
      "float"
    ];
  };
  # Colours of the fixed Caelestia scheme (aurora): violet base, pink tertiary as accent.
  palette = import ./caelestia/lib/palette.nix { inherit lib; };
  c = name: "#${palette.${name}}";
  icon-theme-name = "Papirus-Dark";
  dialogColors = ''
    dialog, messagedialog {
      background-color: ${c "surfaceContainer"};
      color: ${c "onSurface"};
    }

    dialog button.suggested-action,
    messagedialog button.suggested-action {
      background-color: ${c "tertiary"};
      background-image: none;
      color: ${c "onTertiary"};
    }
  '';
  selectionColors = ''
    selection,
    row:selected,
    row:selected:hover,
    treeview.view:selected,
    treeview.view:selected:hover {
      background-color: ${c "secondaryContainer"};
      background-image: none;
      color: ${c "onSecondaryContainer"};
    }
  '';
in
{
  fonts.fontconfig.enable = true;
  home.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.caskaydia-cove
    nerd-fonts.symbols-only
    twemoji-color-font
    noto-fonts-color-emoji
    fantasque-sans-mono
    maple-mono-custom
    corefonts
  ];

  gtk = {
    enable = true;
    font = {
      name = "Maple Mono";
      size = 12;
    };
    theme = {
      name = gtk-theme-name;
      package = gtk-theme;
    };
    iconTheme = {
      name = icon-theme-name;
      package = pkgs.papirus-icon-theme.override { color = "violet"; };
    };
    cursorTheme = {
      name = "Qogir-Light";
      package = pkgs.qogir-icon-theme;
      size = 48;
    };

    gtk3 = {
      extraCss = lib.optionalString roseFrost (dialogColors + selectionColors + ''
        menu, .menu, popover.background {
          background-color: ${c "surfaceContainerHigh"};
          color: ${c "onSurface"};
        }

        menuitem:hover {
          background-color: ${c "surfaceContainerHighest"};
          color: ${c "onSurface"};
        }

        menuitem:selected {
          background-color: ${c "secondaryContainer"};
          color: ${c "onSecondaryContainer"};
        }
      '');
      extraConfig = {
        gtk-application-prefer-dark-theme = lib.mkForce true;
      };
    };

    gtk4 = {
      extraCss = lib.optionalString roseFrost (dialogColors + selectionColors + ''
        popover contents {
          background-color: ${c "surfaceContainerHigh"};
          color: ${c "onSurface"};
        }

        popover modelbutton:hover {
          background-color: ${c "surfaceContainerHighest"};
          color: ${c "onSurface"};
        }

        popover modelbutton:selected,
        listview row:selected,
        columnview row:selected,
        gridview child:selected {
          background-color: ${c "secondaryContainer"};
          background-image: none;
          color: ${c "onSecondaryContainer"};
        }
      '');
      theme = {
        name = gtk-theme-name;
        package = gtk-theme;
      };
      extraConfig = {
        gtk-application-prefer-dark-theme = lib.mkForce true;
      };
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      gtk-theme = gtk-theme-name;
      icon-theme = icon-theme-name;
      color-scheme = "prefer-dark";
    };
  };

  home.pointerCursor = {
    enable = true;
    name = "Qogir-Light";
    package = pkgs.qogir-icon-theme;
    size = 48;
    gtk.enable = true;
    x11 = {
      enable = true;
      defaultCursor = "left_ptr";
    };
  };
  xresources.properties = {
    "Xcursor.size" = 48;
    "Xcursor.theme" = "Qogir-Light";
  };
}
