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
    piece
    ;
  read =
    at: omit: replacement:
    (weave {
      inherit at;
      pieces = [
        {
          pattern = { loom, ... }: {
            includes = [ "fringe" ];
            inherit omit;
            weave = { loom, ... }: { marks = [ "woven-${loom}" ]; };
          };
          fringe = piece "fringe";
        }
        { pattern = replacement; }
      ];
    }).has;
  replace = {
    weave = genMerge.mkForce { marks = [ "plain" ]; };
  };
in
{
  construct = [ "a-cut-travels-with-the-list-that-survives" ];
  check = asserts (
    read "hall" [ "fringe" ] replace == "plain"
    && read "chapel" [ "fringe" ] replace == "plain"
    && read "hall" [ ] replace == "fringe plain"
    && read "hall" [ "fringe" ] { } == "woven-chapel"
  );
}
