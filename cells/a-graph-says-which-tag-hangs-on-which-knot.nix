# A pattern holds two knots written in place, and each knot a tag for the shuttle, written in place too. The graph says that
# the warp knot leads to the warp tag and the weft knot to the weft tag, for one who asked and for all who did.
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
  knot = n: piece n // names [ ({ shuttle, ... }: piece "${n}-tag-${shuttle}") ];
  w = weave {
    pieces = [
      {
        pattern =
          { loom, ... }:
          names [
            (knot "warp")
            (knot "weft")
          ];
      }
    ];
  };
  # of the two knots, which lead to the tag
  from =
    leads: tag:
    lib.filter (n: leads n tag) [
      "warp"
      "weft"
    ];
  tags = lib.concatMap (n: [
    "${n}-tag-bone"
    "${n}-tag-horn"
  ]);
in
{
  construct = [ "a-graph-says-which-tag-hangs-on-which-knot" ];
  check = asserts (
    w.has == "warp warp-tag-bone warp-tag-horn weft weft-tag-bone weft-tag-horn"
    &&
      lib.all
        (
          leads:
          lib.all (t: from leads t == [ "warp" ]) (tags [ "warp" ])
          && lib.all (t: from leads t == [ "weft" ]) (tags [ "weft" ])
        )
        [
          w.leadsFor
          w.leadsForAny
        ]
  );
}
