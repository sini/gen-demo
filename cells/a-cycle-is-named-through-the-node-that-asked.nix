# `a-cycle-is-named-through-the-node-that-asked` — gen-graph's `cycleThrough` over an OPEN accessor
# (edges alone, no `nodes`). {hem, seam, yoke} holds two simple cycles through `hem`; asked at `hem`
# it answers the first in successor order, `hem → seam → yoke`, not the shorter `hem → seam`, and
# asked at `seam` it answers the walk that begins there. `cuff` reaches that cycle without lying on
# it, so it answers null; `tag` answers its self-loop. `selvedge`'s adjacency throws and no asked
# node reaches it, so it is never read. `cyclePaths`, which partitions the whole graph, refuses the
# same accessor for its missing `nodes`.
{
  asserts,
  genGraph,
}:
let
  m = {
    cuff = [ "hem" ];
    hem = [ "seam" ];
    seam = [
      "yoke"
      "hem"
    ];
    yoke = [ "hem" ];
    tag = [ "tag" ];
    selvedge = throw "selvedge: an adjacency no asked node reaches was read";
  };
  open = {
    edges = id: m.${id};
  };
  refused = v: !(builtins.tryEval (builtins.deepSeq v true)).success;
in
{
  construct = [ "a-cycle-is-named-through-the-node-that-asked" ];
  check = asserts (
    map (genGraph.cycleThrough open) [
      "hem"
      "seam"
      "cuff"
      "tag"
    ] == [
      [
        "hem"
        "seam"
        "yoke"
      ]
      [
        "seam"
        "yoke"
        "hem"
      ]
      null
      [ "tag" ]
    ]
    && refused (genGraph.cyclePaths open)
  );
}
