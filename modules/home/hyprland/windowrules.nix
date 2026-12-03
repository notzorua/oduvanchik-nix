{ useCaelestia, roseFrost, lib, ... }:
{
  # Правила окон, слоёв и рабочих столов — на Lua, в rules.lua (рядом): home-manager кладёт
  # его в ~/.config/hypr/rules.lua и подключает из hyprland.lua (autoLoad).
  # Действует только при configType = "lua".
  wayland.windowManager.hyprland.extraLuaFiles.rules.content =
    builtins.readFile ./rules.lua
    + "\n" + lib.optionalString (!useCaelestia) (builtins.readFile ./rules-single-window.lua + "\n")
    + builtins.readFile ./rules-overlays.lua
    + "\n" + lib.optionalString (!useCaelestia) (builtins.readFile ./rules-single-workspace.lua)
    + lib.optionalString (!roseFrost) ''
      hl.layer_rule({ match = { namespace = "rofi" }, dim_around = true })
    '';
}
