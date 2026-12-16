# shellcheck shell=bash
# ── row -- a definition a leaf's type rejects is refused with its file AND its value, in nixpkgs'
#    `Definition values:` form ──
# The refusal named the option, the type and the file, and left the value for the author to find. The
# arms differ by the one value; the unplanted arm prints it, so an enum refusing every definition
# cannot pass. The second planted arm is gen's own enum, which states its reason first.
row_a_leaf_mismatch_names_its_value='let
  flake = builtins.getFlake (toString ./.);
  genMerge = flake.inputs.gen.lib.modules.merge;
  lib = flake.inputs.nixpkgs.lib;
in (genMerge.evalModuleTree { } [
    { options.ferrule = genMerge.mkOption { type = TYPE; }; }
    { _file = "/demo/ferrule.nix"; ferrule = VALUE; }
  ]).config.ferrule'
row_a_leaf_mismatch_names_its_value_foreign="${row_a_leaf_mismatch_names_its_value/TYPE/lib.types.enum [ \"brass\" \"horn\" ]}"
row_a_leaf_mismatch_names_its_value_gen="${row_a_leaf_mismatch_names_its_value/TYPE/genMerge.types.enum \"ferrule\" [ \"brass\" \"horn\" ]}"
check "T5 a-leaf-mismatch-names-its-value unplanted (a nixpkgs enum takes a member)" \
  "${row_a_leaf_mismatch_names_its_value_foreign/VALUE/\"brass\"}" 0 "" "$tmpdir/a-leaf-mismatch-names-its-value-green.err" 'brass'
check "T5 a-leaf-mismatch-names-its-value planted   (a nixpkgs enum names the value it rejects)" \
  "${row_a_leaf_mismatch_names_its_value_foreign/VALUE/\"icmp\"}" 1 \
  "- In \`/demo/ferrule.nix': \"icmp\"" \
  "$tmpdir/a-leaf-mismatch-names-its-value-red.err"
check "T5 a-leaf-mismatch-names-its-value unplanted (a gen enum takes a member)" \
  "${row_a_leaf_mismatch_names_its_value_gen/VALUE/\"brass\"}" 0 "" "$tmpdir/a-leaf-mismatch-names-its-value-green-gen.err" 'brass'
check "T5 a-leaf-mismatch-names-its-value planted   (a gen enum names the value it rejects)" \
  "${row_a_leaf_mismatch_names_its_value_gen/VALUE/\"icmp\"}" 1 \
  "- In \`/demo/ferrule.nix': \"icmp\"" \
  "$tmpdir/a-leaf-mismatch-names-its-value-red-gen.err"
