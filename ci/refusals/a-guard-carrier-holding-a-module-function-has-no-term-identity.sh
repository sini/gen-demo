# shellcheck shell=bash
# ── a guard carrier holding a module function's applied element has no term identity, refused BY NAME
#    (den-hoag-47cn; ADR-0034's sealed limb) ──
# A carrier's term identity is the one mint over its fragments. A module function's applied element is
# sealed, so a carrier holding one has none, and `guardKey` refuses naming the carrier's declared path;
# before, it keyed by source position (`guard-loc:…`). The plant mirrors `a-guard-carrier-carried-by-value`'s
# `pocket` (a first-order guard here, so no gen-rules mount) beside a module function; the unplanted arm is
# the same guard beside a plain definition, `tippet`'s shape, which keys through the mint.
row_a_guard_carrier_holding_a_module_function_has_no_term_identity='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genAspects = gen.lib.aspects.aspects;
  genMerge = gen.lib.modules.merge;
  cnf = { keySemantics.nixos.category = "class"; moduleArgs = { config = true; pkgs = true; }; };
  tree = genMerge.evalModuleTree { } [
    { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
    { aspects.tippet = genAspects.guard (genAspects.pred.has "thimble") { description = "tippet"; }; }
    { aspects.tippet.description = "tippet-plain"; }
    { aspects.pocket = genAspects.guard (genAspects.pred.has "thimble") { description = "pocket"; }; }
    { aspects.pocket = { config, ... }: { includes = [ { description = "hem"; } ]; }; }
  ];
  green = builtins.substring 0 14 (genAspects.guardKey tree.config.aspects.tippet);
  planted = genAspects.guardKey tree.config.aspects.pocket;
  caught = if (builtins.tryEval planted).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 a-guard-carrier-holding-a-module-function-has-no-term-identity unplanted (a guard beside a plain definition keys through the mint)" \
  "${row_a_guard_carrier_holding_a_module_function_has_no_term_identity/BODY/green}" 0 "" \
  "$tmpdir/a-guard-carrier-holding-a-module-function-has-no-term-identity-green.err" 'guard-carrier:'
check "T5 a-guard-carrier-holding-a-module-function-has-no-term-identity planted   (a guard beside a module function is refused by name)" \
  "${row_a_guard_carrier_holding_a_module_function_has_no_term_identity/BODY/planted}" 1 \
  "gen-aspects: identity: the guard carrier at \`pocket\` holds a module function's applied element, which is sealed: it has no identity, so the carrier has none (ADR-0034)." \
  "$tmpdir/a-guard-carrier-holding-a-module-function-has-no-term-identity-red.err"
check "T5 a-guard-carrier-holding-a-module-function-has-no-term-identity catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_a_guard_carrier_holding_a_module_function_has_no_term_identity/BODY/caught}" 0 "" \
  "$tmpdir/a-guard-carrier-holding-a-module-function-has-no-term-identity-catch.err" 'CAUGHT'
