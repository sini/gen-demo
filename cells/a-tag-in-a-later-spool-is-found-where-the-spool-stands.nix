# Each shuttle brings an empty spool, and a basket that holds another spool, which lists the tag in a list of its
# own. The loom has both spools and both tags, asked and built. LIVE CONTROL: the tag in the spool itself. Red where
# the tag is looked for under the number the spool has in its basket: building the loom then ends.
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
    basket
    brought
    has
    spool
    tags
    ;
in
{
  construct = [ "a-tag-in-a-later-spool-is-found-where-the-spool-stands" ];
  check = asserts (
    has [ "basket" "bone" "horn" "spool" "spool" ] (brought {
      own = [
        (spool [ ])
        (basket [ (spool [ { includes = tags; } ]) ])
      ];
    })
    && has [ "basket" "bone" "horn" "spool" "spool" ] (brought {
      own = [
        (spool [ ])
        (basket [ (spool tags) ])
      ];
    })
  );
}
