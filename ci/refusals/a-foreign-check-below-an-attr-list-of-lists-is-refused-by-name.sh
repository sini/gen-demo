# shellcheck shell=bash
# ── a definition a nixpkgs `addCheck` rejects, two nixpkgs containers below the option, is refused BY NAME (ADR-0039) ──
# The shape `a-foreign-check-below-an-attr-list-of-lists-holds-at-depth-two` reads: nixpkgs'
# `attrListOf (listOf (addCheck S check))` over a gen `submodule` `S`. The planted arm defines a selvage the check
# rejects and must end in gen-merge's refusal naming the option path at the list entry and the definition's file. The
# unplanted arm defines one the check accepts and prints its weave, so a read refusing every definition cannot pass;
# the catchable arm holds that the refusal is a throw.
row_a_foreign_check_below_an_attr_list_of_lists_is_refused_by_name='let
  flake = builtins.getFlake (toString ./.);
  genMerge = flake.inputs.gen.lib.modules.merge;
  types = flake.inputs.nixpkgs.lib.types;
  t = genMerge.types;
  selvage = t.submodule { options.weave = genMerge.mkOption { type = t.str; default = "plain"; }; };
  looms = weave: (genMerge.evalModuleTree { } [
      { _file = "looms.nix"; options.looms = genMerge.mkOption { type = types.attrListOf (types.listOf (types.addCheck selvage (v: v.weave != "twill"))); }; }
      { _file = "warp.nix"; config.looms = [ { east = [ { inherit weave; } ]; } ]; }
    ]).config.looms;
  green = (builtins.head (builtins.head (looms "satin")).east).weave;
  planted = builtins.deepSeq (looms "twill") "SERVED";
  caught = if (builtins.tryEval planted).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 a-foreign-check-below-an-attr-list-of-lists-is-refused-by-name unplanted (a selvage the check accepts is served)" \
  "${row_a_foreign_check_below_an_attr_list_of_lists_is_refused_by_name/BODY/green}" 0 "" \
  "$tmpdir/a-foreign-check-below-an-attr-list-of-lists-is-refused-by-name-green.err" 'satin'
check "T5 a-foreign-check-below-an-attr-list-of-lists-is-refused-by-name planted   (a selvage the check rejects is refused by name)" \
  "${row_a_foreign_check_below_an_attr_list_of_lists_is_refused_by_name/BODY/planted}" 1 \
  "gen-merge: a definition for option \`looms.east.\"[definition 1-entry 1]\"' is not of type \`submodule'. Definition values:" \
  "$tmpdir/a-foreign-check-below-an-attr-list-of-lists-is-refused-by-name-red.err"
check "T5 a-foreign-check-below-an-attr-list-of-lists-is-refused-by-name catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_a_foreign_check_below_an_attr_list_of_lists_is_refused_by_name/BODY/caught}" 0 "" \
  "$tmpdir/a-foreign-check-below-an-attr-list-of-lists-is-refused-by-name-catch.err" 'CAUGHT'
