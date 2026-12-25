{ useCaelestia, roseFrost, lib, ... }: {
  imports = [
    ./aseprite/aseprite.nix           # pixel art editor
    ./audacious/audacious.nix         # music player
    ./bat.nix                         # better cat command
    ./browser.nix                     # firefox based browser
    ./btop.nix                        # resouces monitor 
    ./cava.nix                        # audio visualizer
    ./direnv.nix                      # per-project dev shells
    ./fastfetch/fastfetch.nix         # fetch tool
    ./fzf.nix                         # fuzzy finder
    ./gaming.nix                      # packages related to gaming
    ./gigaide.nix
    ./ghostty/ghostty.nix             # terminal
    ./git.nix                         # version control
    ./gnome.nix                       # gnome apps
    ./gtk.nix                         # gtk theme
    ./hyprland                        # window manager
    ./kitty.nix                       # terminal
    ./lazygit.nix
    ./camera.nix                      # camera gui
    ./nemo.nix                        # file manager
    ./nvim.nix                        # neovim editor
    ./obsidian.nix
    ./p10k/p10k.nix
    ./packages                        # other packages
    ./power-source.nix                # fluff: профиль питания по батарее и розетке
    ./retroarch.nix  
    ./rofi/rofi.nix                   # launcher
    ./../../scripts/scripts.nix       # personal scripts
    ./ssh.nix                         # ssh config
    ./spicetify.nix                   # spotify client
    ./superfile/superfile.nix         # terminal file manager
  ] ++ lib.optionals (!useCaelestia) [
    ./swayosd.nix
    ./swaync/swaync.nix
  ] ++ [
    ./xdg-mimes.nix                   # xdg config
    ./zsh                             # shell
    
    ./telegram.nix                    # telegram
    ./unity.nix
    ./vscodium.nix                    # code editor
  ]
    ++ lib.optional (roseFrost && !useCaelestia) ./noctalia.nix
    ++ lib.optional useCaelestia ./caelestia;
  home.sessionPath = [
    "$HOME/.local/bin"
  ];
}
