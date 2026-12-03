_:

{
  caelestiaShellSettings.session = {
    dragThreshold = 30;
    enabled = true;
    vimKeybinds = true;
    icons = {
      logout = "logout";
      shutdown = "power_settings_new";
      hibernate = "bedtime";
      reboot = "cached";
    };
    commands = {
      logout = [
        "loginctl"
        "terminate-session"
        "self"
      ];
      shutdown = [
        "systemctl"
        "poweroff"
      ];
      hibernate = [
        "systemctl"
        "suspend"
      ];
      reboot = [
        "systemctl"
        "reboot"
      ];
    };
  };

  caelestiaShellSettings.lock = {
    enabled = false;
    recolourLogo = false;
    hideNotifs = true;
  };
}
