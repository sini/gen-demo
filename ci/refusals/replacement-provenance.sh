# shellcheck shell=bash
row_replacement_provenance='let
  bind = (builtins.getFlake (toString ./.)).inputs.gen.lib.substrate.bind;
  first = {
    bindings.ply = 1;
    provenance.ply.source = "spinner";
    contracts.ply = bind.contract.mk { message = "expected positive ply"; } (p: p > 0);
  };
  use = layer: (bind.wrap (bind.composeWith [ first layer ]) ({ ply, ... }: toString ply)).module {};
  good = use { bindings.ply = 2; };
  unnamed = use { bindings.ply = -1; };
  named = use { bindings.ply = -1; provenance.ply.source = "weaver"; };
in BODY'
check "T5 replacement-provenance unplanted (later value wins)" \
  "${row_replacement_provenance/BODY/good}" 0 "" "$tmpdir/replacement-good.err" '2'
check "T5 replacement-provenance planted (no inherited source)" \
  "${row_replacement_provenance/BODY/unnamed}" 1 \
  "gen-bind: contract violation: expected positive ply (provenance unavailable)" "$tmpdir/replacement-unnamed.err"
check "T5 replacement-provenance planted (own source)" \
  "${row_replacement_provenance/BODY/named}" 1 \
  "gen-bind: contract violation: expected positive ply (provided by 'weaver')" "$tmpdir/replacement-named.err"
check "T5 replacement-provenance catchable (both contract failures)" \
  "${row_replacement_provenance/BODY/if (builtins.tryEval unnamed).success || (builtins.tryEval named).success then \"ADMITTED\" else \"CAUGHT\"}" 0 "" "$tmpdir/replacement-caught.err" 'CAUGHT'
