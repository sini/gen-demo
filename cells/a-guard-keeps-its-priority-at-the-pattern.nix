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
  );
}
