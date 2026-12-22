{ pkgs, ... }:
{
  programs = {
    steam = {
      enable = true;
      gamescopeSession.enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
      
      # Steam с Millennium (темы/плагины). Пакет из nixpkgs: flake из репозитория
      # Millennium (packages/nix) удалён, см. docs.steambrew.app.
      package = pkgs.steamWithMillennium;
    };

    gamescope = {
      enable = true;
      capSysNice = true;
      args = [
        "--rt"
        "--expose-wayland"
      ];
    };

    # Feral GameMode: на время игры — governor performance, renice и т. п.
    # Запуск в Steam: `gamemoderun %command%` (на fluff: `nvidia-offload gamemoderun %command%`)
    gamemode.enable = true;
  };

  hardware.steam-hardware.enable = true;
  services.joycond.enable = true;

  # Для новых версий NixOS используем hardware.graphics
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # Критично для Proton!
  };
}
