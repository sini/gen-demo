# `cone-rank-over-a-gapped-cone` — gen-graph's `coneRank` orders a chosen set of nodes. `hem` depends on
# `yoke` through `placket`. With `placket` left out the set has a gap and is refused, catchably: ranked
# alone, `hem` would come before the node it depends on. With `placket` in, the order is producers-first.
# A set whose edges leave and do not come back is served. Reds on a gen-graph that ranks across a gap.
{
  asserts,
  genGraph,
}:
let
  accessor.edges =
    id:
    {
      hem = [ "placket" ];
      placket = [ "yoke" ];
      yoke = [ ];
    }
    .${id};
  rank = cone: (genGraph.coneRank accessor cone).order;
in
{
  construct = [ "a-cone-with-a-gap-has-no-rank" ];
  check = asserts (
    !(builtins.tryEval (rank [
      "hem"
      "yoke"
    ])).success
    &&
      rank [
        "hem"
        "placket"
        "yoke"
      ] == [
        "yoke"
        "placket"
        "hem"
      ]
    &&
      rank [
        "hem"
        "placket"
      ] == [
        "placket"
        "hem"
      ]
  );
}
