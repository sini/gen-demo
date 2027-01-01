# Two panels list one spool, which holds a guard on the shuttle, and behind the guard the tag and the hem. One panel
# cuts the hem. By way of the other nothing does, so the loom has the spool once, both tags and the hem, asked and
# built, whichever panel is read first. LIVE CONTROL: where both panels cut the hem it stays out. Red where the hem
# is looked for behind the guard of the first panel alone.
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
    behindAShuttle
    has
    piece
    spool
    tags
    weave
    ;
  panels =
    first: second: order:
    let
      includes = [
        (spool [
          (behindAShuttle (order (tags ++ [ "hem" ])))
        ])
      ];
    in
    weave
      (order [
        "panel"
        "valance"
      ])
      {
        panel = {
          omit = first;
          inherit includes;
        };
        valance = {
          omit = second;
          inherit includes;
        };
        hem = piece "hem";
      };
in
{
  construct = [ "a-guard-in-a-spool-opens-each-way-the-spool-is-listed" ];
  check = asserts (
    has [ "bone" "hem" "horn" "spool" ] (panels [ "hem" ] [ ])
    && has [ "bone" "hem" "horn" "spool" ] (panels [ ] [ "hem" ])
    && has [ "bone" "horn" "spool" ] (panels [ "hem" ] [ "hem" ])
  );
}
