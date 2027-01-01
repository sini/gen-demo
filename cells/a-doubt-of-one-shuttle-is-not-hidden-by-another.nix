# The tag is there for bone; for horn it tests a name that nobody supplies, so nothing decides it. Where horn asks, the tag is
# refused by name, also where bone asks too and gets an answer. Where the condition is false for horn, it is off for
# horn and bone has the tag.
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
  inherit (genAspects) guard pred;
  forBone = pred.eq [ "shuttle" ] "bone";
  woven =
    who: knot: condition:
    (weave {
      closed = false;
      pieces = [
        {
          pattern = { shuttle, ... }: names (if who == "both" || shuttle == who then [ "knot" ] else [ ]);
          inherit knot;
          tag = guard condition (piece "tag");
        }
      ];
    }).has;
  unsure = pred.any [
    forBone
    (pred.has "selvage")
  ];
  knots = [
    (names [ "tag" ])
    ({ loom, ... }: names [ "tag" ])
    ({ }: names [ "tag" ])
  ];
in
{
  construct = [ "a-doubt-of-one-shuttle-is-not-hidden-by-another" ];
  check = asserts (
    lib.all (
      knot:
      woven "both" knot unsure == "refused"
      && woven "horn" knot unsure == "refused"
      && woven "bone" knot unsure == "tag"
      && woven "both" knot forBone == "tag"
    ) knots
  );
}
