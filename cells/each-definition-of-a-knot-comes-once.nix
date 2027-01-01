# The knot has a definition for the loom and one for the shuttle, in two files. Both shuttles ask for it: the loom's is there
# once and each shuttle's once, however the way is written. In the second program a hall and one of its shuttles ask
# for a knot with a list for the bobbin, which the shuttle's definition takes away: for the shuttle, and not for the
# hall.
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
  ways = {
    plain = names [ "knot" ];
    loom = { loom, ... }: names [ "knot" ];
    empty = { }: names [ "knot" ];
    any = { ... }: names [ "knot" ];
    shuttle = { shuttle, ... }: names [ "knot" ];
  };
  twoDefinitions =
    way:
    (weave {
      pieces = [
        {
          pattern = { shuttle, ... }: names [ "way" ];
          inherit way;
          knot = { shuttle, ... }: piece "knot-${shuttle}";
        }
        { knot = { loom, ... }: piece "knot"; }
      ];
    }).has;
  inTheHall =
    members:
    (weave {
      at = "hall";
      inherit members;
      pieces = [
        {
          pattern = { loom, shuttle, ... }: names [ "knot" ];
          knot =
            {
              loom,
              shuttle,
              bobbin,
              ...
            }:
            piece "knot-${bobbin}" // names [ "fringe" ];
          fringe = piece "fringe";
        }
        { knot = { shuttle, ... }: piece "knot-${shuttle}" // names (genMerge.mkForce [ ]); }
      ];
    }).has;
in
{
  construct = [ "each-definition-of-a-knot-comes-once" ];
  check = asserts (
    lib.all (way: twoDefinitions way == "knot knot-bone knot-horn") (builtins.attrValues ways)
    && inTheHall [ "pattern" ] == "knot-bone knot-horn knot-silk"
    && inTheHall [ "knot" ] == "fringe knot-silk"
    &&
      inTheHall [
        "pattern"
        "knot"
      ] == "fringe knot-bone knot-horn knot-silk"
  );
}
