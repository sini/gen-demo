# `a-nullable-chain-at-depth` — a-nullable-chain-at-depth-serves-and-refuses-by-name, den-hoag-t93en. `nullOr` nested
# 64 deep over `int` holds one definition at the chain's bottom: the leaf `int` judges it there, under the whole
# descent, and a refusal renders its option path there too. The chain serves 5 and refuses "s" catchably, at an
# identifier path (`chain.deep`) and at a keyword path (`chain."if"`), the two arms of the path rendering (the
# by-name text is `ci/refusals/`'s row). A chain that served "s", or aborted where it should refuse, reds the cell.
{
  asserts,
  genMerge,
}:
let
  t = genMerge.types;
  nest = n: if n == 0 then t.int else t.nullOr (nest (n - 1));
  read =
    name: defs:
    (genMerge.evalModuleTree { } (
      [ { options.chain.${name} = genMerge.mkOption { type = nest 64; }; } ]
      ++ map (d: { chain.${name} = d; }) defs
    )).config.chain.${name};
  refused = v: !(builtins.tryEval (builtins.deepSeq v null)).success;
in
{
  construct = [ "a-nullable-chain-at-depth-serves-and-refuses-by-name" ];
  check = asserts (
    read "deep" [ 5 ] == 5
    && read "if" [ 5 ] == 5
    && refused (read "deep" [ "s" ])
    && refused (read "if" [ "s" ])
  );
}
