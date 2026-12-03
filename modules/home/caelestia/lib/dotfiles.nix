{ pkgs, ... }:

let
  mkOpacityFallback =
    path:
    { vendor, target }:
    ''
      ${path} = (
        if ${path} == null or ${path} == ${toString vendor}
        then ${toString target}
        else ${path}
        end
      )'';
  jqBool = value: if value then "true" else "false";
  mkBoolDefault = path: value: ''
    if ${path} == null
    then ${path} = ${jqBool value}
    else .
    end'';
  mutableSeedHelper = pkgs.writeShellApplication {
    name = "wahrwelt-mutable-seed";
    runtimeInputs = [ pkgs.python3 ];
    text = ''
      exec python3 ${./mutable-seed.py} "$@"
    '';
  };
in
{
  inherit mkBoolDefault;

  mkOpacityDefault =
    trans: path:
    mkOpacityFallback path {
      vendor = trans.vendorShell;
      target = trans.shell;
    };

  mutableJsonShellHelpers = ''
    ensure_real_directory() {
      local target="$1"

      run "${mutableSeedHelper}/bin/wahrwelt-mutable-seed" \
        ensure-dir "$HOME" "$target"
    }

    seed_json_object() {
      local target="$1"
      local source="$2"
      local home_replacement="''${3:-}"
      local filter="''${4:-}"

      shift 4 || shift "$#"

      run "${mutableSeedHelper}/bin/wahrwelt-mutable-seed" \
        seed-json-object "$HOME" "$target" "$source" "$home_replacement" \
        "${pkgs.jq}/bin/jq" "$filter" "$@"
    }
  '';
}
