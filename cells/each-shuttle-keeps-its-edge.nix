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
  cloth =
    at:
    (weave {
      inherit at;
      pieces = [
        {
          pattern = { shuttle, ... }: names [ "border" ];
          border =
            { loom, ... }:
            names [
              ({ shuttle, ... }: piece "edge-${shuttle}")
            ];
        }
        { pattern = { shuttle, ... }: piece "stripe-${shuttle}"; }
      ];
    }).has;
in
{
  construct = [ "each-shuttle-keeps-its-edge" ];
  check = asserts (
    cloth "chapel" == "edge-bone edge-horn stripe-bone stripe-horn"
    && cloth "bone" == "edge-bone stripe-bone"
  );
}
