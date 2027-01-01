# The bight is a plain aspect, and the tag for a shuttle stands in its list: written there as a function, or by its name.
# The loop is for a shuttle and its bobbin, and only bone has one. Whoever leads to the bight, the written tag is there for
# the same shuttles as the named one: for bone where the loop leads there, for both where the loom does.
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
  tag = { shuttle, ... }: piece "tag-${shuttle}";
  loop =
    {
      loom,
      shuttle,
      bobbin,
      ...
    }:
    names [ "bight" ];
  woven =
    at: written: pattern:
    (weave {
      inherit at;
      pieces = [
        {
          inherit loop pattern tag;
          bight = names [ (if written then tag else "tag") ];
        }
      ];
    }).has;
  both = at: pattern: [
    (woven at true pattern)
    (woven at false pattern)
  ];
  twice = x: [
    x
    x
  ];
in
{
  construct = [ "a-tag-written-in-a-plain-knot-is-tied-for-who-asked" ];
  check = asserts (
    # the loop alone leads to it, asked from the hall, the loom and the shuttle
    both "hall" (names [ "loop" ]) == twice "tag-bone"
    && both "chapel" (names [ "loop" ]) == twice "tag-bone"
    && both "bone" (names [ "loop" ]) == twice "tag-bone"
    && both "horn" (names [ "loop" ]) == twice ""
    # the pattern leads to it as well: the loom gives it to both shuttles, and the hall, which holds no loom, to bone
    &&
      both "hall" (names [
        "loop"
        "bight"
      ]) == twice "tag-bone"
    &&
      both "chapel" (names [
        "loop"
        "bight"
      ]) == twice "tag-bone tag-horn"
  );
}
