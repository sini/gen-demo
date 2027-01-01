# Bone reaches the knot twice, by a plain aspect and by a function, and has it once. Where the loom lists the knot itself,
# in either order, the knot is for the whole loom and each shuttle has its tag, once.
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
  aspects = {
    pattern =
      { shuttle, ... }:
      names (
        if shuttle == "bone" then
          [
            "near"
            "far"
          ]
        else
          [ ]
      );
    near = names [ "knot" ];
    far = { loom, ... }: names [ "near" ];
    knot = { loom, ... }: piece "knot" // names [ "tag" ];
    tag = { shuttle, ... }: piece "tag-${shuttle}";
  };
  woven =
    members:
    (weave {
      pieces = [ aspects ];
      inherit members;
    }).has;
in
{
  construct = [ "two-ways-to-a-knot-tie-it-once" ];
  check = asserts (
    woven [ "pattern" ] == "knot tag-bone"
    &&
      woven [
        "pattern"
        "knot"
      ] == "knot tag-bone tag-horn"
    &&
      woven [
        "knot"
        "pattern"
      ] == "knot tag-bone tag-horn"
  );
}
