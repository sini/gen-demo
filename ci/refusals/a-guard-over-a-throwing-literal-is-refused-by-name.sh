# shellcheck shell=bash
# ── a guard over a literal that throws is refused BY NAME, catchably ──
# Nix keeps only that a value failed, not its message, so the refusal names the aspect and the failing
# value's path inside its literal (`lit-payload-throws`); before, the renderer interpolated the witness's
# null message and the evaluation aborted past `tryEval` (`cannot coerce null to a string`). The unplanted
# arm is the same guard over a plain literal, which fires and serves its body.
row_a_guard_over_a_throwing_literal_is_refused_by_name='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genAspects = gen.lib.aspects.aspects;
  genMerge = gen.lib.modules.merge;
  gv = genAspects.mkGuardVocab { };
  fire = v: (gv.applyGuard { thimble.name = "cortex"; } (genMerge.evalModuleTree { } [
    { options.aspects = (genAspects.mkAspectSchema { }).mkAspectOption { }; }
    { aspects.dup = genAspects.guard (genAspects.pred.eq [ "thimble" "name" ] v) { description = "hem"; }; }
  ]).config.aspects.dup);
  green = (fire "cortex").description;
  planted = builtins.deepSeq (fire (throw "T")) "SERVED";
  caught = if (builtins.tryEval planted).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 a-guard-over-a-throwing-literal-is-refused-by-name unplanted (the same guard over a plain literal serves its body)" \
  "${row_a_guard_over_a_throwing_literal_is_refused_by_name/BODY/green}" 0 "" \
  "$tmpdir/a-guard-over-a-throwing-literal-is-refused-by-name-green.err" 'hem'
check "T5 a-guard-over-a-throwing-literal-is-refused-by-name planted   (a literal that throws is refused by name)" \
  "${row_a_guard_over_a_throwing_literal_is_refused_by_name/BODY/planted}" 1 \
  "gen-aspects.guard: aspect \`dup\`: lit-payload-throws: a value in this guard's term fails when it is read (at its literal path []); Nix keeps only that it failed, not its message, so the value itself must be corrected" \
  "$tmpdir/a-guard-over-a-throwing-literal-is-refused-by-name-red.err"
check "T5 a-guard-over-a-throwing-literal-is-refused-by-name catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_a_guard_over_a_throwing_literal_is_refused_by_name/BODY/caught}" 0 "" \
  "$tmpdir/a-guard-over-a-throwing-literal-is-refused-by-name-catch.err" 'CAUGHT'
