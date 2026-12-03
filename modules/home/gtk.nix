{ lib, pkgs, roseFrost, ... }:
let
  gtk-theme-name = "Colloid-Green-Dark-Gruvbox";
  gtk-theme = pkgs.colloid-gtk-theme.override {
    colorVariants = [ "dark" ];
    themeVariants = [ "green" ];
    tweaks = [
      "gruvbox"
      "rimless"
      "float"
    ];
  };
  icon-theme-name = "Papirus-Dark";
  dialogColors = ''
    dialog, messagedialog {
      background-color: #2b2030;
      color: #f6eee8;
    }

    dialog button.suggested-action,
    messagedialog button.suggested-action {
      background-color: #f2a9c3;
      background-image: none;
      color: #351f2b;
    }
  '';
  selectionColors = ''
    selection,
    row:selected,
    row:selected:hover,
    treeview.view:selected,
    treeview.view:selected:hover {
      background-color: #403052;
      background-image: none;
      color: #f3edff;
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
      package = pkgs.papirus-icon-theme.override { color = "green"; };
    };
    cursorTheme = {
      name = "Qogir-Light";
      package = pkgs.qogir-icon-theme;
      size = 48;
    };

    gtk3 = {
      extraCss = lib.optionalString roseFrost (dialogColors + selectionColors + ''
        menu, .menu, popover.background {
          background-color: #3e2d46;
          color: #f6eee8;
        }

        menuitem:hover {
          background-color: #30263f;
          color: #f3edff;
        }

        menuitem:selected {
          background-color: #403052;
          color: #f3edff;
        }
      '');
      extraConfig = {
        gtk-application-prefer-dark-theme = lib.mkForce true;
      };
    };

    gtk4 = {
      extraCss = lib.optionalString roseFrost (dialogColors + selectionColors + ''
        popover contents {
          background-color: #3e2d46;
          color: #f6eee8;
        }

        popover modelbutton:hover {
          background-color: #30263f;
          color: #f3edff;
        }

        popover modelbutton:selected,
        listview row:selected,
        columnview row:selected,
        gridview child:selected {
          background-color: #403052;
          background-image: none;
          color: #f3edff;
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
