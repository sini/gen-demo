# Each shuttle brings a spool that holds its tag. The loom lists two bolts of one output path, and the second holds
# the tag too. The two are equal to Nix, so the second is dropped with what it holds, and the spool, which the loom
# has once, leads to both tags: asked and built. LIVE CONTROLS: two empty bolts change nothing, and where bone alone
# brings the spool there is no tag of horn's. Red where the graph takes horn's tag for found in the dropped bolt.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
  inputs,
  lib,
}:
let
  L = import ../fixtures/two-shuttles-at-a-loom {
    inherit
      genAspects
      genDelivery
      genMerge
      inputs
      lib
      ;
  };
  inherit (L)
    bolt
    brought
    has
    spool
    tags
    ;
in
{
  construct = [ "a-dropped-bolt-hides-no-shuttles-tag" ];
  check = asserts (
    has [ "bolt" "bone" "horn" "spool" ] (brought {
      shared = [
        (bolt [ ])
        (bolt tags)
      ];
      own = [ (spool tags) ];
    })
    && has [ "bolt" "bone" "horn" "spool" ] (brought {
      shared = [
        (bolt [ ])
        (bolt [ ])
      ];
      own = [ (spool tags) ];
    })
    && has [ "bone" "spool" ] (brought {
      boneOnly = [ (spool tags) ];
    })
  );
}
