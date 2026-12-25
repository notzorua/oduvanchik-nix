{ pkgs, username, ... }:
{
  # Add user to libvirtd group
  users.users.${username}.extraGroups = [ "libvirtd" ];

  # Install necessary packages
  environment.systemPackages = with pkgs; [
    virt-manager
    virt-viewer
    spice
    # spice-gtk ставит virtualisation.spiceUSBRedirection ниже
    spice-protocol
    virtio-win
    win-spice
    adwaita-icon-theme
  ];

  # Manage the virtualisation services
  virtualisation = {
    libvirtd = {
      enable = true;
      qemu = {
        swtpm.enable = true;
      };
    };
    spiceUSBRedirection.enable = true;
    # Docker на обоих хостах. enableOnBoot = false: служба не висит с загрузки (ноутбук от
    # батареи), а запускается сама при первом обращении к /run/docker.sock. Группа docker
    # для пользователя — в user.nix (по сути права root).
    docker = {
      enable = true;
      enableOnBoot = false;
    };
  };
  services.spice-vdagentd.enable = true;
}
