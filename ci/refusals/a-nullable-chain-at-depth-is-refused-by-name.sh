# shellcheck shell=bash
# ── a nullable chain at depth is refused by name (gen-merge den-hoag-t93en) ──
# `nullOr` nested 64 deep over `int` holding "s" is refused by the leaf `int` at the chain's bottom, and the refusal
# names the option path: `chain.deep` prints bare, and `chain."if"` quotes its keyword segment, the two arms of the
# path rendering. The unplanted arm is a value the leaf takes (5), so a chain refusing everything cannot pass it; each
# planted arm exits 1 with its path's text, so a chain serving "s", aborting, or rendering the path wrong cannot.
row_a_nullable_chain_at_depth_is_refused_by_name='let
  flake = builtins.getFlake (toString ./.);
  genMerge = flake.inputs.gen.lib.modules.merge;
  t = genMerge.types;
  nest = n: if n == 0 then t.int else t.nullOr (nest (n - 1));
in toString (genMerge.evalModuleTree { } [
    { _file = "/demo/chain-decl.nix"; options.chain.NAME = genMerge.mkOption { type = nest 64; }; }
    { _file = "/demo/chain.nix"; chain.NAME = VALUE; }
  ]).config.chain.NAME'
row_a_nullable_chain_deep="${row_a_nullable_chain_at_depth_is_refused_by_name//NAME/deep}"
row_a_nullable_chain_if="${row_a_nullable_chain_at_depth_is_refused_by_name//NAME/\"if\"}"
check "T5 a-nullable-chain-at-depth-is-refused-by-name unplanted (5 at chain.deep: the leaf takes it, served)" "${row_a_nullable_chain_deep/VALUE/5}" 0 "" \
  "$tmpdir/a-nullable-chain-at-depth-is-refused-by-name-green.err" '5'
check "T5 a-nullable-chain-at-depth-is-refused-by-name planted   (\"s\" at chain.deep: refused, the path printed bare)" "${row_a_nullable_chain_deep/VALUE/\"s\"}" 1 \
  "gen-merge: a definition for option \`chain.deep' is not of the expected type: expected type 'int' but value \"s\" is of type 'string'" \
  "$tmpdir/a-nullable-chain-at-depth-is-refused-by-name-red-deep.err"
check "T5 a-nullable-chain-at-depth-is-refused-by-name planted   (\"s\" at chain.\"if\": refused, the keyword segment quoted)" "${row_a_nullable_chain_if/VALUE/\"s\"}" 1 \
  "gen-merge: a definition for option \`chain.\"if\"' is not of the expected type: expected type 'int' but value \"s\" is of type 'string'" \
  "$tmpdir/a-nullable-chain-at-depth-is-refused-by-name-red-if.err"
