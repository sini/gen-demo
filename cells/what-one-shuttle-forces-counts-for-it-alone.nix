# The loom's definition of the knot lists a fringe, horn's definition forces another list. What horn forces counts for horn:
# bone keeps the fringe, and where the loom lists the knot itself, the loom keeps it for bone. What horn leaves out is left
# out for horn alone, too.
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
  woven = wovenFor (_: true);
  # `asks`: which shuttles the pattern gives the knot to
  wovenFor =
    asks: members: knot:
    (weave {
      inherit members;
      pieces = [
        {
          pattern = { shuttle, ... }: names (if asks shuttle then [ "knot" ] else [ ]);
          knot = { loom, ... }: names [ "fringe" ];
          fringe = { shuttle, ... }: piece "fringe-${shuttle}";
          bead = { shuttle, ... }: piece "bead-${shuttle}";
        }
        { inherit knot; }
      ];
    }).has;
  hornForces =
    { shuttle, ... }: names (if shuttle == "horn" then genMerge.mkForce [ "bead" ] else [ ]);
  hornOmits = { shuttle, ... }: { omit = if shuttle == "horn" then [ "fringe" ] else [ ]; };
  both = { shuttle, ... }: names [ "bead" ];
in
{
  construct = [ "what-one-shuttle-forces-counts-for-it-alone" ];
  check = asserts (
    woven [ "pattern" ] hornForces == "bead-horn fringe-bone"
    && woven [ "pattern" "knot" ] hornForces == "bead-horn fringe-bone"
    && woven [ "pattern" ] hornOmits == "fringe-bone"
    # bone alone asks: what horn says of a knot that it did not ask for brings horn nothing
    && wovenFor (shuttle: shuttle == "bone") [ "pattern" ] hornForces == "fringe-bone"
    && woven [ "pattern" ] both == "bead-bone bead-horn fringe-bone fringe-horn"
  );
}
