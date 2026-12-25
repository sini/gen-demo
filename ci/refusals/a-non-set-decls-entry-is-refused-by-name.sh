# shellcheck shell=bash
# ── a `decls` entry that is not an attribute set is refused BY NAME, catchably, where it is read
#    (gen-scope den-hoag-pn626; ADR-0025 item 1) ──
# gen-scope's `mkRoots` built each node's `decls` with a `//` over the caller's entry, so a non-set
# entry aborted past `tryEval` (`expected a set but found an integer`) the moment the node's `decls`
# was read. The entry is now tested inline at that read and refused under `mkRoots`' name, naming the
# node and the value's type, never the value. Nothing is checked before it is read: the unplanted arm
# reads `selvedge` beside the same malformed `bobbin` and answers, so a check that walked every entry
# would red it.
row_a_non_set_decls_entry_is_refused_by_name='let
  S = (builtins.getFlake (toString ./.)).inputs.gen.lib.substrate.scope;
  roots = S.mkRoots {
    decls = {
      bobbin = 5;
      selvedge = { weave = "plain"; };
    };
  };
in BODY'
check "T5 a-non-set-decls-entry-is-refused-by-name unplanted (a good entry beside the malformed one answers; the answer is the assertion)" \
  "${row_a_non_set_decls_entry_is_refused_by_name/BODY/roots.nodes.selvedge.decls.weave}" 0 "" \
  "$tmpdir/a-non-set-decls-entry-is-refused-by-name-green.err" 'plain'
check "T5 a-non-set-decls-entry-is-refused-by-name planted   (the int entry, refused by mkRoots' name)" \
  "${row_a_non_set_decls_entry_is_refused_by_name/BODY/builtins.toJSON roots.nodes.bobbin.decls}" 1 \
  "gen-scope.mkRoots: \`decls\` gives node 'bobbin' an int, not an attribute set." \
  "$tmpdir/a-non-set-decls-entry-is-refused-by-name-red.err"
check "T5 a-non-set-decls-entry-is-refused-by-name catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_a_non_set_decls_entry_is_refused_by_name/BODY/if (builtins.tryEval (builtins.deepSeq roots.nodes.bobbin.decls true)).success then \"ADMITTED\" else \"CAUGHT\"}" 0 "" \
  "$tmpdir/a-non-set-decls-entry-is-refused-by-name-catch.err" 'CAUGHT'
