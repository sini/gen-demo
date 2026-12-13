# `a-nullable-chain-at-depth` — a-nullable-chain-at-depth-serves-and-refuses-by-name, den-hoag-t93en. `nullOr` nested 64
# deep over `int`: nothing above the leaf reads `int`, so the leaf is first demanded at the chain's bottom when this
# cell runs alone (in a shared evaluation another cell may force it first; the cell does not meter, so that changes
# nothing it reads). The chain serves 5 and refuses "s" catchably (the by-name text, at two option paths, is
# `ci/refusals/`'s row). A chain that served "s", or aborted where it should refuse, reds the cell.
{
  asserts,
  genMerge,
}:
let
  t = genMerge.types;
  nest = n: if n == 0 then t.int else t.nullOr (nest (n - 1));
  read =
    defs:
    (genMerge.evalModuleTree { } (
      [ { options.chain = genMerge.mkOption { type = nest 64; }; } ] ++ map (d: { chain = d; }) defs
    )).config.chain;
  refused = v: !(builtins.tryEval (builtins.deepSeq v null)).success;
in
{
  construct = [ "a-nullable-chain-at-depth-serves-and-refuses-by-name" ];
  check = asserts (read [ 5 ] == 5 && refused (read [ "s" ]));
}
