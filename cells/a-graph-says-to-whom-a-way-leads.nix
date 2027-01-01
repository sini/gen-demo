# Does bone's pattern lead to horn's tag? Both reach the one knot between them, so the graph of content says yes for any. Asked for
# bone it is no, and bone's own tag is yes. Horn leaves its tag out: then horn's pattern leads to no tag of horn's.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
  genRules,
  inputs,
  lib,
}:
let
  inherit
    (import ../fixtures/asked-for.nix {
      inherit
        genAspects
        genDelivery
        genMerge
        genRules
        inputs
        lib
        ;
    })
    names
    piece
    weave
    ;
  woven =
    knot: omit:
    weave {
      pieces = [
        {
          pattern =
            { shuttle, ... }:
            piece "pattern-${shuttle}"
            // names [ "knot" ]
            // {
              omit = if shuttle == omit then [ "tag" ] else [ ];
            };
          inherit knot;
          tag = { shuttle, ... }: piece "tag-${shuttle}";
        }
      ];
    };
  knots = [
    (piece "knot" // names [ "tag" ])
    ({ loom, ... }: piece "knot" // names [ "tag" ])
    ({ }: piece "knot" // names [ "tag" ])
    ({ loom, ... }: piece "knot" // names [ ({ shuttle, ... }: piece "tag-${shuttle}") ])
  ];
in
{
  construct = [ "a-graph-says-to-whom-a-way-leads" ];
  check = asserts (
    lib.all (
      knot:
      let
        graph = woven knot null;
      in
      !(graph.leadsFor "pattern-bone" "tag-horn")
      && graph.leadsFor "pattern-bone" "tag-bone"
      && graph.leadsFor "pattern-horn" "tag-horn"
      # what the one knot leads to for any who asked
      && graph.leadsForAny "pattern-bone" "tag-horn"
    ) knots
    &&
      lib.all
        (
          knot:
          let
            graph = woven knot "horn";
          in
          graph.leadsFor "pattern-bone" "tag-bone" && !(graph.leadsFor "pattern-horn" "tag-horn")
        )
        [
          (builtins.elemAt knots 0)
          (builtins.elemAt knots 1)
          (builtins.elemAt knots 2)
        ]
  );
}
