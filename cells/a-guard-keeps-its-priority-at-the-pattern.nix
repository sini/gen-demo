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
    weave
    names
    piece
    ;
  guard = genAspects.guard (genAspects.pred.has "loom");
  marked = priority: { weave = priority { marks = [ "pattern" ]; }; };
  # the tag of the loom's two shuttles, bone's with the priority and horn's without
  tags =
    priority:
    { shuttle, ... }:
    {
      weave = (if shuttle == "bone" then priority else lib.id) { marks = [ "tag-${shuttle}" ]; };
    };
  read =
    item:
    (weave {
      pieces = [
        {
          pattern = names [
            item
            "border"
          ];
          border = piece "border";
        }
      ];
    }).has;
in
{
  construct = [ "a-guard-keeps-its-priority-at-the-pattern" ];
  check = asserts (
    read (guard (marked genMerge.mkForce)) == "border pattern"
    && read (guard (marked genMerge.mkDefault)) == "border pattern"
    && read ({ loom, ... }: marked genMerge.mkForce) == "border pattern"
    &&
      read (guard {
        weave.marks = genMerge.mkForce [ "pattern" ];
      }) == {
        asked = "border pattern";
        woven = "pattern";
      }
    # one function for both shuttles: their tags rank against each other, and the border is not asked
    && (read (tags genMerge.mkForce)).woven == "border tag-bone"
    && (read (tags genMerge.mkDefault)).woven == "border tag-horn"
    && read (tags lib.id) == "border tag-bone tag-horn"
    # a named piece in a function's list ends its priority too
    &&
      read ({ loom, ... }: names [ ({ name = "inset"; } // marked genMerge.mkForce) ]) == "border pattern"
  );
}
