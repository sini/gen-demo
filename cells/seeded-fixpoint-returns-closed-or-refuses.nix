# `seeded-fixpoint-returns-closed-or-refuses`. gen-graph's `seededFixpoint` adds one edge,
# `spool → heddle`, to the closure already held over `awl → twill → spool`. A step joining the new
# edges with the accumulator on both sides answers the closure computed cold; a step extending only
# the new edges never reaches `awl → heddle` and is refused, catchably; the same step answers the
# cold closure once the held closure is added to the frontier, which is the remedy the refusal
# prints; and an empty frontier is served over a closed seed and refused over an open one. Red if an
# incomplete closure is returned, or a complete one refused.
{
  asserts,
  genGraph,
}:
let
  loom = {
    awl = [ "twill" ];
    twill = [ "spool" ];
    spool = [ "heddle" ];
  };
  names = [
    "awl"
    "heddle"
    "spool"
    "twill"
  ];
  sorted = builtins.mapAttrs (_: builtins.sort builtins.lessThan);
  cold = sorted (
    genGraph.transitiveClosure { } {
      nodes = names;
      edges = id: loom.${id} or [ ];
    }
  );
  held = {
    awl = [
      "twill"
      "spool"
    ];
    twill = [ "spool" ];
  };
  arrival = {
    spool = [ "heddle" ];
  };
  over = genGraph.compose { nodes = names; };
  join = first: second: over { inherit first second; };
  bothSided = dF: acc: genGraph.unionEdges (join dF acc) (join acc dF);
  oneSided = dF: _acc: join dF loom;
  # the answer as a set of edges, or `null` where the call refuses
  answer =
    seed: frontier: step:
    let
      m = genGraph.seededFixpoint { } { inherit seed frontier step; };
      r = builtins.tryEval (builtins.deepSeq m m);
    in
    if r.success then sorted r.value else null;
in
{
  construct = [ "a-held-closure-takes-an-added-edge-whole-or-refuses" ];
  check = asserts (
    cold.awl == [
      "heddle"
      "spool"
      "twill"
    ]
    && answer held arrival bothSided == cold
    && answer held arrival oneSided == null
    && answer held (genGraph.unionEdges held arrival) oneSided == cold
    && answer held { } bothSided == sorted held
    && answer loom { } bothSided == null
  );
}
