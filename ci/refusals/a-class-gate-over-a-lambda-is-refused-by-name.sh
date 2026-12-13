# shellcheck shell=bash
# ── a class-share gate over a function-bearing candidate is refused BY NAME, catchably (den-hoag-47cn;
#    ADR-0025 item 1) ──
# `gateCore` decides by the toJSON image of candidate and real, and toJSON aborts beyond `tryEval` on a
# function. The gate guards every toJSON it takes over a caller value, so a candidate holding a function is
# refused naming the operand. The plant mirrors `share-class`'s `plainCore` over the same four bolts, with
# `pewter`'s `spool` turned into a function; the unplanted arm is the same pair with `spool` a string,
# which gates true.
row_a_class_gate_over_a_lambda_is_refused_by_name='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genClass = gen.lib.aspects.class;
  bolts = {
    pewter = { weave = "plain"; spool = "linen"; };
    damask = { weave = "plain"; spool = "sateen"; };
    grosgrain = { weave = "twill"; gauge = "fine"; };
    faille = { weave = "twill"; gauge = "coarse"; };
  };
  plainClass = builtins.head (builtins.filter (c: c.key == "plain") (genClass.mkClasses (_: p: p.weave) bolts));
  plainCore = genClass.mkCore { class = plainClass; projection = "selvage"; projections = bolts; };
  gateOver = candidate: (genClass.gateCore plainCore { inherit candidate; real = bolts.pewter; }).gate;
  green = if gateOver (genClass.applyCoreMerge plainCore bolts.pewter) then "GATE-TRUE" else "GATE-FALSE";
  lambdaGate = gateOver (bolts.pewter // { spool = _: "linen"; });
  planted = if lambdaGate then "ADMITTED" else "DECIDED-FALSE";
  caught = if (builtins.tryEval lambdaGate).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 a-class-gate-over-a-lambda-is-refused-by-name unplanted (a string spool gates true)" \
  "${row_a_class_gate_over_a_lambda_is_refused_by_name/BODY/green}" 0 "" \
  "$tmpdir/a-class-gate-over-a-lambda-is-refused-by-name-green.err" 'GATE-TRUE'
check "T5 a-class-gate-over-a-lambda-is-refused-by-name planted   (a function spool is refused by name)" \
  "${row_a_class_gate_over_a_lambda_is_refused_by_name/BODY/planted}" 1 \
  "gen-class: gateCore: candidate must be toJSON-serialisable (it holds a function)" \
  "$tmpdir/a-class-gate-over-a-lambda-is-refused-by-name-red.err"
check "T5 a-class-gate-over-a-lambda-is-refused-by-name catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_a_class_gate_over_a_lambda_is_refused_by_name/BODY/caught}" 0 "" \
  "$tmpdir/a-class-gate-over-a-lambda-is-refused-by-name-catch.err" 'CAUGHT'
