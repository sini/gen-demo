# shellcheck shell=bash
# ── row -- a misspelt option holding a set whose member aborts is refused by name, and the consumer's
#    `tryEval` catches it ──
# The undeclared-option refusal printed the misplaced value in full, so a member that aborts turned the
# refusal into an uncatchable abort: the consumer's own `tryEval` could not stop it. A set or a list now
# prints its kind and no member is forced. The unplanted arm reads the declared option with nothing
# misspelt beside it, so a reader that refused everything cannot pass it.
row_an_undeclared_compound_holding_an_abort_is_a_named_refusal='let
  genMerge = (builtins.getFlake (toString ./.)).inputs.gen.lib.modules.merge;
  read = extra: (genMerge.evalModuleTree { } ([
    { options.ferrule = genMerge.mkOption { default = "brass"; }; }
  ] ++ extra)).config.ferrule;
  misspelt = [ { _file = "/demo/ferule.nix"; ferule = { gauge = abort "PRINTED"; }; } ];
  caught = let r = builtins.tryEval (read misspelt); in if r.success then r.value else "refused";
in BODY'
check "T5 an-undeclared-compound-holding-an-abort-is-a-named-refusal unplanted (the declared option is read with nothing misspelt beside it)" \
  "${row_an_undeclared_compound_holding_an_abort_is_a_named_refusal/BODY/read [ ]}" 0 "" \
  "$tmpdir/an-undeclared-compound-holding-an-abort-is-a-named-refusal-green.err" 'brass'
check "T5 an-undeclared-compound-holding-an-abort-is-a-named-refusal planted   (the consumer's tryEval catches the refusal; the aborting member is never forced)" \
  "${row_an_undeclared_compound_holding_an_abort_is_a_named_refusal/BODY/caught}" 0 "" \
  "$tmpdir/an-undeclared-compound-holding-an-abort-is-a-named-refusal-caught.err" 'refused'
check "T5 an-undeclared-compound-holding-an-abort-is-a-named-refusal planted   (the refusal names the option and the file, and prints the set by its kind)" \
  "${row_an_undeclared_compound_holding_an_abort_is_a_named_refusal/BODY/read misspelt}" 1 \
  "In \`/demo/ferule.nix': <a set>" \
  "$tmpdir/an-undeclared-compound-holding-an-abort-is-a-named-refusal-red.err"
