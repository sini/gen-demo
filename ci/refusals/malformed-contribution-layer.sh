# shellcheck shell=bash
row_malformed_contribution_layer='let
  union = (builtins.getFlake (toString ./.)).inputs.gen.lib.framework.assemble.unionContributions { };
  layer = decls: (union [
    { name = "ground"; nodes = [ "pewter" ]; inherit decls; }
    { name = "finish"; decls.pewter.tacked = true; }
  ]).decls.pewter;
  good = builtins.toJSON (layer { pewter.spool = "linen"; });
  bad = builtins.toJSON (layer { pewter = 5; });
  caught = if (builtins.tryEval (builtins.deepSeq (layer 5) null)).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 malformed-contribution-layer unplanted (two records contribute)" \
  "${row_malformed_contribution_layer/BODY/good}" 0 "" "$tmpdir/malformed-contribution-layer-green.err" '{"spool":"linen","tacked":true}'
check "T5 malformed-contribution-layer planted (a later record cannot hide a malformed layer)" \
  "${row_malformed_contribution_layer/BODY/bad}" 1 \
  'gen-assemble: contribution `ground` requires a set for decls.pewter' "$tmpdir/malformed-contribution-layer-red.err"
check "T5 malformed-contribution-layer catchable (a malformed decls is caught)" \
  "${row_malformed_contribution_layer/BODY/caught}" 0 "" "$tmpdir/malformed-contribution-layer-catch.err" 'CAUGHT'
