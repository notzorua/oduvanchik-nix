{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/core
    ../../modules/core/vsftpd.nix
    ../../modules/core/lamp.nix
    ../../modules/core/samba-lab.nix
  ];

  services.upower.enable = true;
  # Let power-profiles-daemon manage the CPU policy instead of forcing performance at boot.
  services.power-profiles-daemon.enable = true;
  systemd.services.power-profiles-daemon = {
    wants = [ "asusd.service" ];
    after = [ "asusd.service" ];
    # Keep ASUS charge limits and other settings; hand off only profile and EPP management.
    preStart = ''
      busctl() {
        ${pkgs.systemd}/bin/busctl --system --timeout=5s "$@"
      }

      for property in ChangePlatformProfileOnAc ChangePlatformProfileOnBattery PlatformProfileLinkedEpp; do
        current=$(busctl get-property xyz.ljones.Asusd /xyz/ljones xyz.ljones.Platform "$property")
        if [ "$current" != "b false" ]; then
          busctl set-property xyz.ljones.Asusd /xyz/ljones xyz.ljones.Platform "$property" b false
        fi
      done
    '';
  };

  # Яркость: вместо nvidia_wmi_ec_backlight (не управляет экраном) — родной регулятор amdgpu (iGPU 780M)
  boot.kernelParams = [ "acpi_backlight=native" ];

  # Гибридная графика: всё рисует iGPU AMD 780M (к ней подключён eDP-1),
  # RTX 3050 — только по запросу: nvidia-offload <программа>.
  # Только для fluff: у stem (i5-12400F) встроенной графики нет.
  hardware.nvidia = {
    # Закреплено: с 620.85.02 RTX не спит — ~24 Вт от батареи, с 595.112.07 на том же ядре 7.3.9 —
    # 11–13 Вт (25.12.2026). Снять после версии новее 620.85.02 (CLAUDE.md, «Открытые задачи»).
    # Хеши — из nixpkgs 2786a2a7. mkForce: в общем hardware.nix стоит stable.
    package = lib.mkForce (
      config.boot.kernelPackages.nvidiaPackages.mkDriver {
        version = "595.112.07";
        sha256_64bit = "sha256-Gjjs1Tii2mIypzMBhAY69Z6fyUbJCMylVb0HkJhIufA=";
        sha256_aarch64 = "sha256-7qQuOKX9xS/wpKa+bEOqsS2euJjJu182vl+6UU6bxR0=";
        openSha256 = "sha256-nQnXGCcvo4i7eGaVft3Xc9dRUPPH0v9Zi87cfI4i/Ys=";
        settingsSha256 = "sha256-2bWSou/9J3EojhSRXBol/+yGGu2XZ6EuCptb5qXHM14=";
        persistencedSha256 = "sha256-cGMEUXN7WPu822zZDLTSu6Owj8VXG4PNmhe9oKqMMKI=";
      }
    );
    # mkForce: в общем modules/core/hardware.nix стоит false (для stem)
    powerManagement.finegrained = lib.mkForce true; # RTX засыпает (D3cold), когда не нужна
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = false; # свой nvidia-offload ниже: штатный не снимает переменные сеанса
      amdgpuBusId = "PCI:5@0:0:0"; # 0000:05:00.0
      nvidiaBusId = "PCI:1@0:0:0"; # 0000:01:00.0
    };
    # Без KMS на NVIDIA: с modeset=1 nvidia_drm поднимает NVKMS, тот создаёт дисплейный канал
    # и блокирует сон (GC6), пока считает какой-то выход активным → runtime_usage=1, RTX не засыпает.
    # Экраны fluff — на AMD; offload (renderD128, PRIME) должен работать и без KMS.
    # mkForce: NixOS ставит modeset=1 и fbdev=1 при prime.offload / modesetting (общий hardware.nix).
    moduleParams.nvidia-drm = {
      modeset = lib.mkForce 0;
      fbdev = lib.mkForce 0;
    };
  };

  # Стабильные имена карт для AQ_DRM_DEVICES: номера cardN могут меняться между загрузками,
  # а пути /dev/dri/by-path содержат «:», который в AQ_DRM_DEVICES — разделитель списка.
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", KERNEL=="card[0-9]*", KERNELS=="0000:05:00.0", SYMLINK+="dri/amd-igpu"
    SUBSYSTEM=="drm", KERNEL=="card[0-9]*", KERNELS=="0000:01:00.0", SYMLINK+="dri/nvidia-dgpu"
  '';

  # Hyprland (Aquamarine) открывает только AMD — иначе держит card1 и RTX не засыпает.
  # Читается до hyprland.lua, поэтому задаётся здесь (PAM-окружение сеанса lightdm), а не в конфиге Hyprland.
  # Цена: HDMI и USB-C DP подключены к NVIDIA и в Hyprland не работают. Временно вернуть HDMI:
  #   1) убрать moduleParams.nvidia-drm выше (без KMS на NVIDIA выходов нет вообще);
  #   2) здесь "/dev/dri/amd-igpu:/dev/dri/nvidia-dgpu" (AMD первой — рендер остаётся на ней) или убрать переменную;
  #   затем nh os boot . и перезагрузка (Hyprland выбирает карты только при запуске). RTX тогда не будет засыпать.
  environment.sessionVariables = {
    AQ_DRM_DEVICES = "/dev/dri/amd-igpu";

    # EGL и Vulkan видят только Mesa/AMD — иначе каждое GL/Vulkan-приложение (Hyprland, swaync, GTK4)
    # при запуске грузит библиотеки NVIDIA, держит /dev/nvidia0 и RTX не засыпает.
    # Оба пути — 64 и 32 бит: в 50_mesa.json полный путь к 64-битной libEGL_mesa.
    # Снимаются в nvidia-offload. Откат: убрать обе переменные и вернуть enableOffloadCmd = true.
    __EGL_VENDOR_LIBRARY_FILENAMES = "/run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json:/run/opengl-driver-32/share/glvnd/egl_vendor.d/50_mesa.json";
    VK_DRIVER_FILES = "/run/opengl-driver/share/vulkan/icd.d/radeon_icd.x86_64.json:/run/opengl-driver-32/share/vulkan/icd.d/radeon_icd.i686.json";
  };

  # Как штатный nvidia-offload из nixpkgs (те же 4 переменные), но сначала снимает ограничения сеанса выше.
  # SDL — через X11: с nvidia-drm modeset=0 NVIDIA не выводит в окна Wayland (Vulkan: нет present queue,
  # EGL: не создаётся поверхность), а через Xwayland (GLX, Vulkan xcb) offload работает.
  # SDL_VIDEODRIVER — SDL2, SDL_VIDEO_DRIVER — SDL3 (osu!lazer).
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "nvidia-offload" ''
      unset __EGL_VENDOR_LIBRARY_FILENAMES VK_DRIVER_FILES
      export SDL_VIDEODRIVER=x11 SDL_VIDEO_DRIVER=x11
      export __NV_PRIME_RENDER_OFFLOAD=1
      export __NV_PRIME_RENDER_OFFLOAD_PROVIDER=NVIDIA-G0
      export __GLX_VENDOR_LIBRARY_NAME=nvidia
      export __VK_LAYER_NV_optimus=NVIDIA_only
      exec "$@"
    '')
  ];

  # Sober (Roblox) — всегда на RTX, как nvidia-offload выше, но через переопределение Flatpak:
  # X11 вместо Wayland (с modeset=0 offload в окна Wayland не работает), переменные offload,
  # и снять переменные сеанса: в песочнице нет /run/opengl-driver, с ними не найдётся ни один драйвер.
  # Нужно расширение org.freedesktop.Platform.GL.nvidia-<версия драйвера> — Flatpak ставит его сам при обновлении.
  services.flatpak.overrides.settings."org.vinegarhq.Sober" = {
    Context = {
      sockets = [
        "x11"
        "!wayland"
      ];
      unset-environment = [
        "__EGL_VENDOR_LIBRARY_FILENAMES"
        "VK_DRIVER_FILES"
      ];
    };
    Environment = {
      __NV_PRIME_RENDER_OFFLOAD = "1";
      __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      __VK_LAYER_NV_optimus = "NVIDIA_only";
    };
  };

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
        if ((action.id == "org.freedesktop.udisks2.filesystem-mount" ||
             action.id == "org.freedesktop.udisks2.filesystem-mount-system" ||
             action.id == "org.freedesktop.udisks2.encrypted-unlock" ||
             action.id == "org.freedesktop.udisks2.eject-media" ||
             action.id == "org.freedesktop.udisks2.power-off-drive") &&
            subject.isInGroup("users")) {
            return polkit.Result.YES;
        }
    });
  '';

  networking.firewall.trustedInterfaces = [ "virbr0" ];

  services.asusd = {
    enable = true;
  };

  # Предел зарядки 80 % — бережёт батарею, когда ноутбук подолгу в розетке. Ставится при каждой
  # загрузке: asusd хранит предел в /etc/asusd/asusd.ron, но опция asusdConfig заменила бы весь
  # файл, а asusd пишет туда своё состояние (в том числе для разовой зарядки). Разово до 100 % —
  # алиас charge-full (asusctl battery oneshot): asusd дозарядит и сам вернёт 80 %.
  # Предел, изменённый руками, после перезагрузки снова станет 80 %.
  systemd.services.asusd-charge-limit = {
    description = "Предел зарядки батареи 80 %";
    # asusd — Type=dbus: After ждёт, пока он появится на шине
    requires = [ "asusd.service" ];
    after = [ "asusd.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${lib.getExe' config.services.asusd.package "asusctl"} battery limit 80";
    };
  };

  # Временно: обычный Steam без Millennium. Раньше (flake Millennium) на fluff
  # millennium-typescript-bun-deps давал hash mismatch (github.com/SteamClientHomebrew/Millennium/issues/934).
  # Теперь Millennium из nixpkgs (pkgs.steamWithMillennium) — проверить на fluff отдельно, потом убрать.
  programs.steam.package = lib.mkForce pkgs.steam;
}
