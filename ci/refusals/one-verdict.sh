# shellcheck shell=bash
weave_verdict='let
  i = (builtins.getFlake (toString ./.)).inputs;
  g = i.gen.lib.modules.merge;
  t = i.nixpkgs.lib.types;
  read = dye: (g.evalModuleTree {} [
    { freeformType = g.types.defineType ((t.attrsOf t.anything) // { verify = x: if x.dye == "indigo" then null else "choose indigo"; }); }
    { inherit dye; thread = "silk"; }
  ]).config.thread;
in BODY'
check "T5 one-verdict unplanted (the thread serves)" \
  "${weave_verdict/BODY/read \"indigo\"}" 0 "" "$tmpdir/weave-green.err" 'silk'
check "T5 one-verdict planted   (the thread owes the dye verdict)" \
  "${weave_verdict/BODY/read \"ochre\"}" 1 "choose indigo" "$tmpdir/weave-red.err"
check "T5 one-verdict catchable  (a rejected dye throws)" \
  "${weave_verdict/BODY/if (builtins.tryEval (read \"ochre\")).success then \"ADMITTED\" else \"CAUGHT\"}" 0 "" "$tmpdir/weave-catch.err" 'CAUGHT'
