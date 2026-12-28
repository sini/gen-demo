# shellcheck shell=bash
# ── a marker under a priority over a property, at a guard carrier's nested key, is refused BY NAME ──
# Beside a guard, a nested key's winner that is a priority over a property has the property pushed down
# onto its keys, as a submodule reads it (`guard-carrier-pushes-a-priority-over-a-nested-property`). A
# marker below that property with no keys to take it (`mkBefore` here) is refused by name, as the same
# definitions with no guard are; before, the outer marker's `_type`, `condition` and `content` were served
# as nested keys at rc 0. The unplanted arm is the same priority over the same property holding plain
# keys, which is served.
row_a_marker_under_a_priority_over_a_property_at_a_guard_carriers_nested_key_is_refused_by_name='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genAspects = gen.lib.aspects.aspects;
  genMerge = gen.lib.modules.merge;
  gv = genAspects.mkGuardVocab { };
  fire = v: (gv.applyGuard { thimble.name = "cortex"; } (genMerge.evalModuleTree { } [
    { options.aspects = (genAspects.mkAspectSchema { }).mkAspectOption { }; }
    { aspects.dup = gv.vocab.always { description = "coat"; }; }
    { aspects.dup.sleeve = v; }
  ]).config.aspects.dup).sleeve;
  green = (fire (genMerge.mkForce (genMerge.mkIf true { description = "sleeve"; }))).description;
  planted = builtins.deepSeq (fire (genMerge.mkForce (genMerge.mkIf true (genMerge.mkBefore { description = "sleeve"; })))) "SERVED";
  caught = if (builtins.tryEval planted).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 a-marker-under-a-priority-over-a-property-at-a-guard-carriers-nested-key-is-refused-by-name unplanted (the same priority over plain keys is served)" \
  "${row_a_marker_under_a_priority_over_a_property_at_a_guard_carriers_nested_key_is_refused_by_name/BODY/green}" 0 "" \
  "$tmpdir/a-marker-under-a-priority-over-a-property-at-a-guard-carriers-nested-key-is-refused-by-name-green.err" 'sleeve'
check "T5 a-marker-under-a-priority-over-a-property-at-a-guard-carriers-nested-key-is-refused-by-name planted   (an order marker under mkForce (mkIf true …) is refused by name)" \
  "${row_a_marker_under_a_priority_over_a_property_at_a_guard_carriers_nested_key_is_refused_by_name/BODY/planted}" 1 \
  "gen-aspects.guard: guard carrier at \`dup.sleeve\`: a \`order\` marker sits under mkIf, mkMerge or mkOverride at this nested aspect position. The property is pushed onto the position's keys, as a submodule reads it, and a \`order\` marker has no keys to take it, so the same definitions with no guard are refused too. Write the marker at the key it applies to (\`dup.sleeve.<key>\`), or remove the property around it." \
  "$tmpdir/a-marker-under-a-priority-over-a-property-at-a-guard-carriers-nested-key-is-refused-by-name-red.err"
check "T5 a-marker-under-a-priority-over-a-property-at-a-guard-carriers-nested-key-is-refused-by-name catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_a_marker_under_a_priority_over_a_property_at_a_guard_carriers_nested_key_is_refused_by_name/BODY/caught}" 0 "" \
  "$tmpdir/a-marker-under-a-priority-over-a-property-at-a-guard-carriers-nested-key-is-refused-by-name-catch.err" 'CAUGHT'
