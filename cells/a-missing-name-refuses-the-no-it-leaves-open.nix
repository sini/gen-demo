# `a-missing-name-refuses-the-no-it-leaves-open` — gen-graph's `canReach` over a node list that leaves
# out a name an edge points at. `hem` names `cuff` and `selvedge`, and `selvedge` is not a node: it
# might lead to `welt`, so whether `hem` reaches `welt` is refused. What the listed edges settle is
# answered: `hem` reaches `seam` through `cuff`, and `cuff`, which meets no missing name, does not
# reach `welt`. The control lists `selvedge`: with no edges of its own the answer is no, and leading
# to `welt` it is yes, so a no over the open list would have been a guess.
#
# gen-memo's `why` asks the same walk about an id its caller supplies, which need not be a node, so it
# answers for `selvedge` over the closed relation of an evaluated context. Red with a gen-graph that
# answers the open question with no, and with a gen-memo that hands its node list to a gen-graph that
# refuses.
{
  asserts,
  genGraph,
  genMemo,
  lib,
}:
let
  edgesOf =
    selvedge: id:
    {
      cuff = [ "seam" ];
      hem = [
        "cuff"
        "selvedge"
      ];
      inherit selvedge;
    }
    .${id} or [ ];
  open = {
    nodes = [
      "cuff"
      "hem"
      "seam"
      "welt"
    ];
    edges = edgesOf [ ];
  };
  listed = selvedge: {
    nodes = open.nodes ++ [ "selvedge" ];
    edges = edgesOf selvedge;
  };
  refused = v: !(builtins.tryEval v).success;
  engine.schedule =
    {
      accessor,
      domain,
      base,
      recompute,
      ...
    }:
    lib.fix (s: lib.genAttrs domain (recompute accessor (base // s)));
  worn = genMemo.evaluate { } engine {
    accessor = {
      nodes = [
        "cuff"
        "seam"
      ];
      dependencies = id: if id == "cuff" then [ "seam" ] else [ ];
    };
    recompute =
      _: _: id:
      id;
    hashOf = builtins.hashString "sha256";
  };
in
{
  construct = [ "a-missing-name-refuses-the-no-it-leaves-open" ];
  check = asserts (
    refused (genGraph.canReach open "hem" "welt")
    && genGraph.canReach open "hem" "seam"
    && !(genGraph.canReach open "cuff" "welt")
    && !(genGraph.canReach (listed [ ]) "hem" "welt")
    && genGraph.canReach (listed [ "welt" ]) "hem" "welt"
    && (genMemo.why { } worn "seam" "cuff").verdict == "recomputed"
    && (genMemo.why { } worn "seam" "selvedge").verdict == "unaffected"
  );
}
