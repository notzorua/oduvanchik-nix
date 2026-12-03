{ host, lib, pkgs, useCaelestia, ... }:
{
  # Мониторы — на Lua, в displays.lua (рядом): запасное правило и подключение файлов
  # nwg-displays (~/.config/hypr/monitors.lua и workspaces.lua). Имя displays, а не monitors:
  # monitors.lua в ~/.config/hypr пишет сам nwg-displays. Действует только при configType = "lua".
  wayland.windowManager.hyprland.extraLuaFiles.displays.content =
    lib.optionalString (useCaelestia && host == "fluff") ''
      hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = "auto" })
    '' + builtins.readFile ./displays.lua;

  home.packages = with pkgs; [ nwg-displays ];
}
