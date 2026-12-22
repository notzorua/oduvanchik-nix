# Colours of the fixed scheme (lib/scheme.nix) as { primary = "c691ff"; ... }:
# one source for Caelestia, Hyprland borders, GTK CSS and hyprlock.
{ lib }:
let
  scheme = import ./scheme.nix;
  lines = lib.filter (line: line != "") (lib.splitString "\n" (builtins.readFile scheme.palette));
  entry =
    line:
    let
      parts = lib.splitString " " line;
    in
    assert lib.assertMsg (lib.length parts == 2) "bad line in ${toString scheme.palette}: ${line}";
    lib.nameValuePair (lib.elemAt parts 0) (lib.toLower (lib.elemAt parts 1));
in
lib.listToAttrs (map entry lines)
