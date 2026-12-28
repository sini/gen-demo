# shellcheck shell=bash
# ── a plain body written over a checked guard is refused BY NAME, catchably ──
# A checked guard is returned as it is and never checked again, so a `//` copy of a placed guard that
# writes a plain body reaches its firing with no term. It is refused by name (`body-not-a-term`); before,
# it aborted past `tryEval` on the missing `__bodyTerm`. The unplanted arm fires the original guard.
row_a_plain_body_written_over_a_checked_guard_is_refused_by_name='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genAspects = gen.lib.aspects.aspects;
  genMerge = gen.lib.modules.merge;
  gv = genAspects.mkGuardVocab { };
  tree = (genMerge.evalModuleTree { } [
    { options.aspects = (genAspects.mkAspectSchema { }).mkAspectOption { }; }
    { aspects.dup = genAspects.guard (genAspects.pred.eq [ "thimble" "name" ] "cortex") {
        description = "hem";
        sleeve = genAspects.guard (genAspects.pred.has "thimble") { description = "cuff"; };
      }; }
    ({ config, ... }: { aspects.tuck = config.aspects.dup // { body = { description = "tuck"; }; }; })
  ]).config.aspects;
  fire = gv.applyGuard { thimble.name = "cortex"; };
  green = (fire tree.dup).description;
  planted = builtins.deepSeq (fire tree.tuck) "SERVED";
  caught = if (builtins.tryEval planted).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 a-plain-body-written-over-a-checked-guard-is-refused-by-name unplanted (the original guard fires and serves its body)" \
  "${row_a_plain_body_written_over_a_checked_guard_is_refused_by_name/BODY/green}" 0 "" \
  "$tmpdir/a-plain-body-written-over-a-checked-guard-is-refused-by-name-green.err" 'hem'
check "T5 a-plain-body-written-over-a-checked-guard-is-refused-by-name planted   (the copy is refused by name)" \
  "${row_a_plain_body_written_over_a_checked_guard_is_refused_by_name/BODY/planted}" 1 \
  "gen-aspects.guard: aspect \`tuck\`: body-not-a-term: this guard was checked, but its body is not a guard term: it was written over after the check (a \`//\` copy of a placed guard), and a checked guard is never checked again. Build a new guard instead: \`guard <condition> <body>\`." \
  "$tmpdir/a-plain-body-written-over-a-checked-guard-is-refused-by-name-red.err"
check "T5 a-plain-body-written-over-a-checked-guard-is-refused-by-name catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_a_plain_body_written_over_a_checked_guard_is_refused_by_name/BODY/caught}" 0 "" \
  "$tmpdir/a-plain-body-written-over-a-checked-guard-is-refused-by-name-catch.err" 'CAUGHT'
