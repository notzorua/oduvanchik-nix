# Fixed Caelestia colour scheme (`caelestia scheme list`).
# desktop.nix applies it on every shell start; patches/package.nix installs `palette`
# into the CLI as data/schemes/<name>/<flavour>/<mode>.txt.
# Colours as an attrset (for Hyprland, GTK, hyprlock): lib/palette.nix.
{
  name = "aurora";
  flavour = "main";
  mode = "dark";
  palette = ../schemes/aurora-dark.txt;
}
