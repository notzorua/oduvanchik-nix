{ host, lib, ... }:
{
  programs.zsh = {
    shellAliases = {
      # Utils
      c = "clear";
      cd = "z";
      tt = "gtrash put";
      cat = "bat";
      #nano = "micro";
      code = "codium";
      diff = "delta --diff-so-fancy --side-by-side";
      less = "bat";
      copy = "wl-copy";
      f = "superfile";
      py = "python";
      ipy = "ipython";
      icat = "kitten icat";
      dsize = "du -hs";
      pdf = "tdf";
      open = "xdg-open";
      space = "ncdu";
      man = "batman";

      l = "eza --icons -a --group-directories-first -1 --no-user --long"; # EZA_ICON_SPACING=2
      tree = "eza --icons --tree --group-directories-first";

      # Nixos
      cdnix = "builtin cd ~/nixos-configuration && codium ~/nixos-configuration";
      ns = "nom-shell --run zsh";
      nsp = "nom-shell --run zsh -p";
      nd = "nom develop --command zsh";
      nb = "nom build";
      nc = "nh-notify nh clean all --keep 5";
      nhtest = "nh-notify nh os test";
      nfs = "nh-notify nh os switch";
      nfu = "nh-notify nh os switch --update";
      nsearch = "nh search";

      nixup-profile = "NIXPKGS_ALLOW_UNFREE=1 nix profile upgrade --all --impure";
      nixup = "builtin cd ~/nixos-configuration && git add -A && nh os switch --hostname \"$(hostname -s)\" . && sudo bootcheck";
      # python
      piv = "python -m venv .venv";
      psv = "source .venv/bin/activate";

      warpup = "sudo systemctl start amneziawg-awg0";
      warpdown = "sudo systemctl stop amneziawg-awg0";
      warpstat = "curl -s https://www.cloudflare.com/cdn-cgi/trace | grep -E 'warp=|ip='";
    }
    // lib.optionalAttrs (host == "fluff") {
      # Разово зарядить до 100 %: asusd дозарядит и сам вернёт предел 80 % (hosts/fluff/default.nix).
      charge-full = "asusctl battery oneshot && asusctl battery info";
    };
  };
}
