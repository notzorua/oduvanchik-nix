{ roseFrost, lib, ... }:
let
  # Colours of the fixed Caelestia scheme (aurora).
  palette = import ../caelestia/lib/palette.nix { inherit lib; };
in
{
  programs.ghostty = {
    enable = true;
    enableZshIntegration = true;

    settings = {
      ##### Font #####
      font-family = [
        "Maple Mono"
        # "DejaVu Sans"
      ];
      font-size = 16;
      font-feature = [
        "calt"
        "cv66"
        "ss05"
      ];

      ##### Theme #####
      theme = "aurora";
      background-opacity = if roseFrost then 0.45 else 0.5;
      adjust-cursor-thickness = 1;

      mouse-hide-while-typing = false;

      ##### Window #####;
      window-padding-balance = true;
      window-padding-color = "extend";
      window-decoration = "none";
      window-theme = "ghostty";
      window-inherit-working-directory = false;

      resize-overlay = "never";
      confirm-close-surface = false;
      app-notifications = "no-clipboard-copy";

      bell-features = "no-attention,no-audio,no-system,no-title,no-border";

      gtk-single-instance = false;
      gtk-tabs-location = "bottom";
      gtk-wide-tabs = false;
      gtk-custom-css = "styles/tabs.css";

      auto-update = "off";

      clipboard-read = "allow";
      clipboard-write = "allow";
      clipboard-paste-protection = false;

      mouse-scroll-multiplier = 3;
      selection-clear-on-copy = false;

      ##### Keybinds #####
      keybind = [
        "clear"

        "ctrl+shift+a=select_all"
        "ctrl+shift+c=copy_to_clipboard"
        "ctrl+shift+v=paste_from_clipboard"

        "ctrl+shift+t=new_tab"
        "ctrl+shift+w=close_tab:this"
        "alt+digit_1=goto_tab:1"
        "alt+digit_2=goto_tab:2"
        "alt+digit_3=goto_tab:3"
        "alt+digit_4=goto_tab:4"

        "ctrl+equal=increase_font_size:1"
        "ctrl++=increase_font_size:1"
        "ctrl+-=decrease_font_size:1"
        "ctrl+0=reset_font_size"

        "shift+page_down=scroll_page_down"
        "shift+page_up=scroll_page_up"
      ];
    } // lib.optionalAttrs roseFrost {
      background-blur = true;
      background-opacity-cells = false;
    };

    themes.aurora = {
      background = palette.surface;
      foreground = palette.onSurface;

      cursor-color = palette.primary;

      selection-background = palette.secondaryContainer;
      selection-foreground = palette.onSecondaryContainer;

      # ANSI colours picked for the terminal, not the scheme's term0-15
      palette = [
        "0=231534"
        "1=ffa3b5"
        "2=7fe0b0"
        "3=f5c97a"
        "4=8aa8ff"
        "5=c691ff"
        "6=7ad7f0"
        "7=d0bbe8"

        "8=cbb8ee"
        "9=ff8fa8"
        "10=a3f0c8"
        "11=ffdd9e"
        "12=adc2ff"
        "13=dcb8ff"
        "14=a5e8fa"
        "15=f5ecff"
      ];
    };
  };

  # styles/tabs.css has @name@ placeholders for palette colours.
  xdg.configFile."ghostty/styles/tabs.css".text =
    let
      names = lib.attrNames palette;
    in
    lib.replaceStrings (map (name: "@${name}@") names) (map (name: "#${palette.${name}}") names) (
      builtins.readFile ./styles/tabs.css
    );
}
