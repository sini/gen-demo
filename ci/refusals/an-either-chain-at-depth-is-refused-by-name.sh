# shellcheck shell=bash
# ── an either chain at depth is refused by name (gen-merge den-hoag-t93en) ──
# `oneOf` over 64 `int` members is the left-nested union chain L(63). A definition no member takes is refused by the
# outermost union, and its text descends through every nested union's head judgement to the leaf members, each naming
# the definition it rejects. The unplanted arm is a value every member takes (5), so a chain refusing everything cannot
# pass it; the planted arm exits 1 with the leaf text, so a chain serving "s" or aborting without it cannot.
row_an_either_chain_at_depth_is_refused_by_name='let
  flake = builtins.getFlake (toString ./.);
  genMerge = flake.inputs.gen.lib.modules.merge;
  t = genMerge.types;
in toString (genMerge.evalModuleTree { } [
    { _file = "/demo/chain-decl.nix"; options.chain = genMerge.mkOption { type = t.oneOf (builtins.genList (_: t.int) 64); }; }
    { _file = "/demo/chain.nix"; chain = VALUE; }
  ]).config.chain'
check "T5 an-either-chain-at-depth-is-refused-by-name unplanted (5: every member takes it, served)" "${row_an_either_chain_at_depth_is_refused_by_name/VALUE/5}" 0 "" \
  "$tmpdir/an-either-chain-at-depth-is-refused-by-name-green.err" '5'
check "T5 an-either-chain-at-depth-is-refused-by-name planted   (\"s\": refused, the text descending to the leaf members)" "${row_an_either_chain_at_depth_is_refused_by_name/VALUE/\"s\"}" 1 \
  "gen-merge: option \`chain' has definitions no single \`either' member accepts (\`int' rejects /demo/chain.nix; \`int' rejects /demo/chain.nix;" \
  "$tmpdir/an-either-chain-at-depth-is-refused-by-name-red.err"
