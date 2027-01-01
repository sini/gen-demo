# The pattern gives the knot to bone alone. The knot says nothing of a shuttle: it is a function of the loom, or takes
# nothing, or is a plain aspect. The tag below it takes the shuttle, and it is bone's, however the knot is written and
# however deep the tag stands below it.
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
  boneAlone = { shuttle, ... }: names (if shuttle == "bone" then [ "knot" ] else [ ]);
  tag = { shuttle, ... }: piece "tag-${shuttle}";
  woven =
    knots:
    (weave {
      pieces = [
        (
          {
            pattern = boneAlone;
            inherit tag;
          }
          // knots
        )
      ];
    }).has;
in
{
  construct = [ "a-shared-knot-is-tied-for-the-shuttle-that-asked" ];
  check = asserts (
    woven { knot = { loom, ... }: names [ "tag" ]; } == "tag-bone"
    && woven { knot = { }: names [ "tag" ]; } == "tag-bone"
    && woven { knot = names [ "tag" ]; } == "tag-bone"
    # three knots down, and a function between two plain ones
    &&
      woven {
        knot = { }: names [ "loop" ];
        loop = { loom, ... }: names [ "bight" ];
        bight = { }: names [ "tag" ];
      } == "tag-bone"
    &&
      woven {
        knot = names [ "loop" ];
        loop = { loom, ... }: names [ "bight" ];
        bight = names [ "tag" ];
      } == "tag-bone"
    # the tag written in the knot itself
    && woven { knot = { loom, ... }: names [ tag ]; } == "tag-bone"
  );
}
