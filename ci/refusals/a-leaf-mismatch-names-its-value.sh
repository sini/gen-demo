# shellcheck shell=bash
# ── row -- a definition a nixpkgs leaf rejects is refused with its file AND its value, in nixpkgs'
#    `Definition values:` form ──
# A number, a Boolean and null print; a string is named by its kind.
# The refusal named the option, the type and the file, and left the value for the author to find. The
# arms differ by the one value; the unplanted arm prints it, so an enum refusing every definition
# cannot pass.
row_a_leaf_mismatch_names_its_value='let
  flake = builtins.getFlake (toString ./.);
  genMerge = flake.inputs.gen.lib.modules.merge;
  lib = flake.inputs.nixpkgs.lib;
in (genMerge.evalModuleTree { } [
    { options.ferrule = genMerge.mkOption { type = lib.types.enum [ "brass" "horn" ]; }; }
    { _file = "/demo/ferrule.nix"; ferrule = VALUE; }
  ]).config.ferrule'
check "T5 a-leaf-mismatch-names-its-value unplanted (a nixpkgs enum takes a member)" \
  "${row_a_leaf_mismatch_names_its_value/VALUE/\"brass\"}" 0 "" "$tmpdir/a-leaf-mismatch-names-its-value-green.err" 'brass'
check "T5 a-leaf-mismatch-names-its-value planted   (a nixpkgs enum names the number it rejects)" \
  "${row_a_leaf_mismatch_names_its_value/VALUE/3}" 1 \
  "In \`/demo/ferrule.nix': 3" \
  "$tmpdir/a-leaf-mismatch-names-its-value-red.err"
