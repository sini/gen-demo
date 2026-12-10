# `a-subtree-route-crosses-a-boundary-by-what-the-route-is` — a gather stands at its own declared order. The open
# gather at loom (order [0]) beside a one-node route from nTuft at [1], [0,1] or [0,0,5]: in each the whole gather
# precedes the route (realized last-first, so nTuft reads first). Red if the gather position is folded into
# `order` (`order ++ [ i ]`): [0,1] ties the gather's second cell, and [0,0,5] is spliced in after its first.
{ asserts, subtreeAdmission }:
let
  inherit (subtreeAdmission) order;
  afterGather = [
    "nTuft"
    "nFibre"
    "nThread"
    "nBolt"
    "bobbin"
    "loom"
  ];
  holds = r: r.success && r.value == afterGather;
in
{
  construct = [ "a-subtree-route-crosses-a-boundary-by-what-the-route-is" ];
  check = asserts (holds order.at1 && holds order.at01 && holds order.at005);
}
