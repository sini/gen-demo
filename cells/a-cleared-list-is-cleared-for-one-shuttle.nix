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
  # `pattern` lists the tag by way of `between`; the definition `clears` stands beside it.
  cloth =
    between: clears: at:
    (weave {
      inherit at;
      pieces = [
        {
          pattern = piece "ground" // names [ "border" ];
          border = between;
          tag = { loom, shuttle, ... }: piece "tag-${shuttle}";
        }
        { pattern = clears; }
      ];
    }).has;
  ofTheLoom = { loom, ... }: piece "border" // names [ "tag" ];
  boneClears =
    { loom, shuttle, ... }:
    if shuttle == "bone" then names (genMerge.mkForce [ ]) else { };
  nobodyClears = { loom, shuttle, ... }: { };
in
{
  construct = [ "a-cleared-list-is-cleared-for-one-shuttle" ];
  check = asserts (
    # the loom and the hall keep the border, and the tag is there for horn alone
    cloth ofTheLoom boneClears "chapel" == "border ground tag-horn"
    && cloth ofTheLoom boneClears "hall" == "border ground tag-horn"
    && cloth ofTheLoom boneClears "horn" == "border ground tag-horn"
    && cloth ofTheLoom boneClears "bone" == "ground"
    # the same where the border is plain
    && cloth (names [ "tag" ]) boneClears "chapel" == "ground tag-horn"
    # where nobody clears the list both tags come
    && cloth ofTheLoom nobodyClears "chapel" == "border ground tag-bone tag-horn"
  );
}
