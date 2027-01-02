{
  description = "FrostPhoenix's nixos configuration";
  nixConfig = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
  inputs = {
    caelestia-shell = {
      url = "github:caelestia-dots/shell/v2.5.0";
      inputs = {
        caelestia-cli.follows = "caelestia-cli";
        nixpkgs.follows = "nixpkgs";
        quickshell.follows = "quickshell";
      };
    };
    caelestia-cli = {
      url = "github:caelestia-dots/cli/v1.1.3";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        caelestia-shell.follows = "caelestia-shell";
      };
    };
    quickshell = {
      url = "github:quickshell-mirror/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia.url = "github:noctalia-dev/noctalia";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-throne.url = "github:NixOS/nixpkgs/0726a0ecb6d4e08f6adced58726b95db924cef57";
    #nixpkgs.url = "github:nixos/nixpkgs/nixos-24.11";
    nur.url = "github:nix-community/NUR";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # flake-compat не нужен конфигу напрямую: общий узел для waybar и nix-gaming (follows ниже).
    # Waybar указывал на edolstra/flake-compat — репозиторий переименован, старое имя свободно (repojacking).
    flake-compat = {
      url = "github:NixOS/flake-compat";
      flake = false;
    };
    nix-gaming = {
      url = "github:fufexan/nix-gaming";
      inputs.flake-compat.follows = "flake-compat";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    maple-mono = {
      url = "github:subframe7536/maple-font/c72a3d35f60e5f3770372f2b97f5759b460f4500";
      flake = false;
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser.url = "github:0xc000022070/zen-browser-flake/beta";
    #nixvim.url = "github:dc-tec/nixvim";
    #grub theme
    grubshin-bootpact.url = "github:max-ishere/grubshin-bootpact";
    bootcheck = {
      url = "github:notzorua/bootcheck";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flakeguard = {
      url = "github:notzorua/flakeguard";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprtime = {
      url = "github:notzorua/hyprtime";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Waybar из upstream: в nixpkgs ещё нет Lua-dispatch для Hyprland с configType = "lua".
    # Кэша у Waybar нет (собирается локально в любом случае), follows — чтобы не тянуть его старый nixpkgs.

    # AyuGram от ndfined-crp (есть фальшивые копии — проверять владельца). Кэш: см. system.nix.
    # Без follows намеренно: кэш собран под его nixpkgs, с нашим — хеш другой и локальная компиляция.
    ayugram-desktop.url = "github:ndfined-crp/ayugram-desktop";
  };
  outputs =
    {
      nixpkgs,
      self,
      ...
    }@inputs:
    let
      username = "zoroa";
      system = "x86_64-linux";
      mkHost = host: desktopShell: nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [ (./hosts + "/${host}") ];
        specialArgs = {
          inherit host desktopShell self inputs username;
        };
      };
    in
    {
      nixosConfigurations = {
        stem = mkHost "stem" "caelestia";
        fluff = mkHost "fluff" "caelestia";
        stem-noctalia = mkHost "stem" "noctalia";
        fluff-noctalia = mkHost "fluff" "noctalia";
      };
    };
}
