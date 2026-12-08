# shellcheck shell=bash
# ── grammar-l5-renamed-node-kinds -- the declared-coordinate field is `nodeKinds` at the `cnf` doors and
#    at gen-rules' `mkApply` (den-hoag-7gp66 L5: rows 33 and 20) ──
# The old field `entityKinds` is no published name (den-hoag-ufv7b): no alias and no retired-key entry.
# Row 33: a `cnf` door handed it refuses with the door's plain unknown-option text, CATCHABLY (a
# `tryEval` reads `success = false`), and the refusal does not say "retired" (held by the cross-row
# control in `ci/refusals.sh`). Row 20: `mkApply` keeps native closed formals, so handed the old field
# it dies with the evaluator's "called with unexpected argument", which `tryEval` does NOT catch (the
# den-hoag-dj7nj residue). The unplanted arm reads both doors through `nodeKinds` and asserts a STDOUT
# VALUE, so a library that refused everything cannot pass it. Every addressing is bound in the
# prelude: a `}` inside a `${row/BODY/...}` replacement would end the expansion early.
row_grammar_l5_renamed_node_kinds='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genAspects = gen.lib.aspects.aspects;
  genRules = gen.lib.framework.rules;
  cnf = { keySemantics.nixos.category = "class"; };
  green = builtins.toJSON [
    (genAspects.keyCategory (cnf // { nodeKinds = null; }) "nixos")
    (builtins.isFunction (genRules.mkApply { lambdas = { }; inherit cnf; nodeKinds = null; }))
  ];
  plantedCnf = genAspects.keyCategory (cnf // { entityKinds = null; }) "nixos";
  caughtCnf = if (builtins.tryEval plantedCnf).success then "ADMITTED" else "CAUGHT";
  plantedApply = builtins.seq (genRules.mkApply { lambdas = { }; inherit cnf; entityKinds = null; }) "admitted";
  uncaughtApply = if (builtins.tryEval plantedApply).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 grammar-l5-renamed-node-kinds unplanted (a cnf door and mkApply both read nodeKinds)" \
  "${row_grammar_l5_renamed_node_kinds/BODY/green}" 0 "" "$tmpdir/grammar-l5-renamed-node-kinds-green.err" \
  '["class",true]'
check "T5 grammar-l5-renamed-node-kinds planted   (a cnf door handed entityKinds refuses it as an unknown option)" \
  "${row_grammar_l5_renamed_node_kinds/BODY/plantedCnf}" 1 \
  "gen-aspects.keyCategory: 'entityKinds' is not an option of this door; the options are closed" \
  "$tmpdir/grammar-l5-renamed-node-kinds-red.err"
check "T5 grammar-l5-renamed-node-kinds catchable (the cnf door's refusal is caught by tryEval)" \
  "${row_grammar_l5_renamed_node_kinds/BODY/caughtCnf}" 0 "" "$tmpdir/grammar-l5-renamed-node-kinds-catchable.err" 'CAUGHT'
check "T5 grammar-l5-renamed-node-kinds planted   (mkApply handed entityKinds: the evaluator names the unexpected argument)" \
  "${row_grammar_l5_renamed_node_kinds/BODY/plantedApply}" 1 \
  "called with unexpected argument 'entityKinds'" "$tmpdir/grammar-l5-renamed-node-kinds-apply-red.err"
check "T5 grammar-l5-renamed-node-kinds planted   (the same abort is uncatchable: it passes tryEval, the dj7nj residue)" \
  "${row_grammar_l5_renamed_node_kinds/BODY/uncaughtApply}" 1 \
  "called with unexpected argument 'entityKinds'" "$tmpdir/grammar-l5-renamed-node-kinds-apply-uncaught-red.err"
