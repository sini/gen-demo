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
  shared.pattern = { loom, ... }: piece "loom-${loom}";
  listed.pattern = names [ ({ shuttle, ... }: piece "tag-${shuttle}") ];
  atClass.pattern.weave = { shuttle, ... }: { marks = [ "tag-${shuttle}" ]; };
  read =
    at: extension:
    (weave {
      inherit at;
      pieces = [
        shared
        extension
      ];
    }).has;
  tags =
    extension:
    map (at: read at extension) [
      "bone"
      "horn"
    ];
  expected = [
    "loom-chapel tag-bone"
    "loom-chapel tag-horn"
  ];
in
{
  construct = [ "two-definitions-of-one-pattern" ];
  check = asserts (tags listed == expected && tags atClass == expected);
}
