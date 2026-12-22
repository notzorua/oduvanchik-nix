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
    dialog, messagedialog,
    dialog.background, messagedialog.background {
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
  # GTK3 (Nemo): Colloid writes its colours as literals, so override the widgets themselves.
  # User CSS has a higher priority than the theme in GTK3, so plain selectors win; every
  # state that matters (selected, checked, hover) gets its own rule further down.
  gtk3WindowColors = ''
    window.background, .background {
      background-color: ${c "surface"};
      color: ${c "onSurface"};
    }

    .titlebar, headerbar, menubar, .menubar,
    toolbar, .toolbar, .inline-toolbar,
    .nemo-window .primary-toolbar,
    searchbar > revealer > box, .location-bar,
    actionbar > revealer > box {
      background-color: ${c "surfaceContainerLow"};
      background-image: none;
      color: ${c "onSurface"};
    }

    .view, iconview, treeview.view, textview text, list, notebook,
    .content-view, scrollbar, junction {
      background-color: ${c "surface"};
      color: ${c "onSurface"};
    }

    .sidebar, .sidebar .view, .sidebar treeview.view, .sidebar list,
    placessidebar, placessidebar list, stacksidebar.sidebar list, .navigation-sidebar,
    .nemo-window .nemo-inactive-pane .view:not(:selected) {
      background-color: ${c "surfaceContainerLow"};
      color: ${c "onSurface"};
    }

    /* Colloid accent #BA68C8 -> primary; filled controls with white glyphs use
       primaryContainer: white on primary has contrast 2.4, on primaryContainer 5.1 */
    button:checked, button.suggested-action {
      background-color: ${c "primary"};
      background-image: none;
      color: ${c "onPrimary"};
    }

    button.suggested-action.flat, *:link, *:visited, button.link:visited {
      color: ${c "primary"};
    }

    switch:checked,
    check:checked, check:indeterminate, radio:checked, radio:indeterminate,
    progressbar progress, levelbar block.high, levelbar block:not(.empty),
    treeview.view.progressbar {
      background-color: ${c "primaryContainer"};
    }

    scale highlight {
      background-image: image(${c "primary"});
    }

    scale slider {
      color: ${c "primary"};
      box-shadow: inset 0 0 0 2px ${c "primary"};
    }

    scale slider:hover {
      box-shadow: inset 0 0 0 2px ${c "primary"}, 0 0 0 8px alpha(${c "primary"}, 0.2);
    }

    scale slider:active {
      box-shadow: inset 0 0 0 4px ${c "primary"}, 0 0 0 8px alpha(${c "primary"}, 0.2);
    }

    entry:focus, spinbutton:focus {
      box-shadow: inset 0 0 0 2px ${c "primary"};
    }

    /* Nemo sidebar disk usage bar (drawn yellow-green otherwise) */
    .places-treeview {
      -NemoPlacesTreeView-disk-full-fg-color: ${c "primary"};
      -NemoPlacesTreeView-disk-full-bg-color: ${c "outlineVariant"};
    }
  '';
  # GTK4 / libadwaita: Colloid uses named colours here, redefine them after its @import.
  gtk4NamedColors = ''
    @define-color window_bg_color ${c "surface"};
    @define-color window_fg_color ${c "onSurface"};
    @define-color view_bg_color ${c "surface"};
    @define-color view_fg_color ${c "onSurface"};
    @define-color headerbar_bg_color ${c "surfaceContainerLow"};
    @define-color headerbar_fg_color ${c "onSurface"};
    @define-color headerbar_backdrop_color ${c "surfaceContainerLow"};
    @define-color sidebar_bg_color ${c "surfaceContainerLow"};
    @define-color sidebar_fg_color ${c "onSurface"};
    @define-color sidebar_backdrop_color ${c "surfaceContainerLow"};
    @define-color secondary_sidebar_bg_color ${c "surfaceContainerLow"};
    @define-color secondary_sidebar_fg_color ${c "onSurface"};
    @define-color dialog_bg_color ${c "surfaceContainer"};
    @define-color dialog_fg_color ${c "onSurface"};
    @define-color popover_bg_color ${c "surfaceContainerHigh"};
    @define-color popover_fg_color ${c "onSurface"};
    @define-color accent_bg_color ${c "primary"};
    @define-color accent_fg_color ${c "onPrimary"};
    @define-color accent_color ${c "primary"};
  '';
  selectionColors = ''
    selection,
    .view:selected,
    .view selection,
    iconview:selected,
    .nemo-window .view:selected,
    .nemo-window .view selection,
    label selection,
    flowbox flowboxchild:selected,
    entry selection,
    textview text selection,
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
      extraCss = lib.optionalString roseFrost (gtk3WindowColors + dialogColors + selectionColors + ''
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
      extraCss = lib.optionalString roseFrost (gtk4NamedColors + dialogColors + selectionColors + ''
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
