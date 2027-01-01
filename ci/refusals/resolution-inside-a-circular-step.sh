# shellcheck shell=bash
row_circular_lookup='let
  s = (builtins.getFlake (toString ./.)).inputs.gen.lib.substrate;
  r = (import ./constructs/resolution-inside-a-circular-step.nix {
    genScope = s.scope;
    genView = s.view;
  }).circularLookups;
in builtins.toJSON r.CASE.imports'
check "T5 resolution-inside-a-circular-step unplanted (a stable lookup)" \
  "${row_circular_lookup/CASE/stable}" 0 "" "$tmpdir/circular-stable.err" '["m1"]'
check "T5 resolution-inside-a-circular-step planted (replacing an import is not an ascent)" \
  "${row_circular_lookup/CASE/moving}" 1 \
  "gen-scope: circular attribute on 'n' took a step its declared order does not ascend, at iteration 1" \
  "$tmpdir/circular-moving.err"
