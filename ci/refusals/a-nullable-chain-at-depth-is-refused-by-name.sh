# shellcheck shell=bash
# ── a nullable chain at depth is refused by name (gen-merge den-hoag-t93en) ──
# `nullOr` nested 64 deep over `int`. A definition the leaf rejects is refused at the leaf, under the whole descent, and
# its text names the option path: `chain.deep` as written, and `chain."if"` with the keyword quoted. The unplanted arm is
# a value the leaf takes (5), so a chain refusing everything cannot pass it; each planted arm exits 1 with the leaf
# text at its own path, so a chain serving "s", aborting without the text, or rendering the path otherwise cannot.
row_a_nullable_chain_at_depth_is_refused_by_name_deep='let
  flake = builtins.getFlake (toString ./.);
  genMerge = flake.inputs.gen.lib.modules.merge;
  t = genMerge.types;
  nest = n: if n == 0 then t.int else t.nullOr (nest (n - 1));
in toString (genMerge.evalModuleTree { } [
    { _file = "/demo/chain-decl.nix"; options.chain.deep = genMerge.mkOption { type = nest 64; }; }
    { _file = "/demo/chain.nix"; chain.deep = VALUE; }
  ]).config.chain.deep'
row_a_nullable_chain_at_depth_is_refused_by_name_keyword='let
  flake = builtins.getFlake (toString ./.);
  genMerge = flake.inputs.gen.lib.modules.merge;
  t = genMerge.types;
  nest = n: if n == 0 then t.int else t.nullOr (nest (n - 1));
in toString (genMerge.evalModuleTree { } [
    { _file = "/demo/chain-decl.nix"; options.chain."if" = genMerge.mkOption { type = nest 64; }; }
    { _file = "/demo/chain.nix"; chain."if" = "s"; }
  ]).config.chain."if"'
check "T5 a-nullable-chain-at-depth-is-refused-by-name unplanted (5: the leaf takes it, served)" "${row_a_nullable_chain_at_depth_is_refused_by_name_deep/VALUE/5}" 0 "" \
  "$tmpdir/a-nullable-chain-at-depth-is-refused-by-name-green.err" '5'
check "T5 a-nullable-chain-at-depth-is-refused-by-name planted   (\"s\" at chain.deep: refused at the leaf, the path as written)" "${row_a_nullable_chain_at_depth_is_refused_by_name_deep/VALUE/\"s\"}" 1 \
  "gen-merge: a definition for option \`chain.deep' is not of the expected type: expected type 'int' but value \"s\" is of type 'string'" \
  "$tmpdir/a-nullable-chain-at-depth-is-refused-by-name-red.err"
check "T5 a-nullable-chain-at-depth-is-refused-by-name planted   (\"s\" at chain.\"if\": refused at the leaf, the keyword quoted)" "$row_a_nullable_chain_at_depth_is_refused_by_name_keyword" 1 \
  "gen-merge: a definition for option \`chain.\"if\"' is not of the expected type: expected type 'int' but value \"s\" is of type 'string'" \
  "$tmpdir/a-nullable-chain-at-depth-is-refused-by-name-red-keyword.err"
