# `an-either-chain-at-depth` — an-either-chain-at-depth-serves-and-refuses-by-name, den-hoag-t93en. `oneOf` over 64
# members folds to the left, so it is the union chain L(63), L(n) = either L(n − 1) int, where every member choice asks
# the nested union's head judgement and every refusal descends through it to the leaves. The chain serves 5, and
# refuses "s" and the conflicting definitions 5, 5, 6 catchably (the by-name text is `ci/refusals/`'s row). A chain
# that served "s", or aborted where it should refuse, reds the cell.
{
  asserts,
  genMerge,
}:
let
  t = genMerge.types;
  chain = t.oneOf (builtins.genList (_: t.int) 64);
  read =
    defs:
    (genMerge.evalModuleTree { } (
      [ { options.chain = genMerge.mkOption { type = chain; }; } ] ++ map (d: { chain = d; }) defs
    )).config.chain;
  refused = v: !(builtins.tryEval (builtins.deepSeq v null)).success;
in
{
  construct = [ "an-either-chain-at-depth-serves-and-refuses-by-name" ];
  check = asserts (
    read [ 5 ] == 5
    && refused (read [ "s" ])
    && refused (read [
      5
      5
      6
    ])
  );
}
