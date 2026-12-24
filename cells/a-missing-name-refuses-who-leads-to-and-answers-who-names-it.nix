# `a-missing-name-refuses-who-leads-to-and-answers-who-names-it` — gen-graph over a node list that
# leaves out a name an edge points at. `hem` names `selvedge`, which is not a node: it might lead to
# `seam`, so who leads to `seam` is refused, while who names `seam`, and who names `selvedge`, are
# answered. The control is the same edges with `selvedge` listed, which answers all three.
{
  asserts,
  genGraph,
}:
let
  open = {
    nodes = [
      "cuff"
      "hem"
      "seam"
    ];
    edges =
      id:
      {
        cuff = [ "seam" ];
        hem = [ "selvedge" ];
      }
      .${id} or [ ];
  };
  listed = open // {
    nodes = open.nodes ++ [ "selvedge" ];
  };
  refused = v: !(builtins.tryEval (builtins.deepSeq v true)).success;
in
{
  construct = [ "a-missing-name-refuses-who-leads-to-and-answers-who-names-it" ];
  check = asserts (
    refused (genGraph.dependentsOf open "seam")
    && genGraph.dependentsOf open "selvedge" == [ "hem" ]
    && genGraph.directDependentsOf open "seam" == [ "cuff" ]
    && genGraph.directDependentsOf open "selvedge" == [ "hem" ]
    && genGraph.dependentsOf listed "seam" == [ "cuff" ]
    && genGraph.dependentsOf listed "selvedge" == [ "hem" ]
  );
}
