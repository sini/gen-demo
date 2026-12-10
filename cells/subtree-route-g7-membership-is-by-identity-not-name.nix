# `a-subtree-route-crosses-a-boundary-by-what-the-route-is` — G7 (K6). loom → nThread: nThread binds bolt and thread by IDENTITY, and the node `bobbin` is
# spelled as an identifier, so the route walks `within` and gathers loom alone, and the published
# innermost view reads bobbin as the entity it binds. Red if membership is by node name (`across`,
# delivering bobbin's content into a receiver inside thread).
{ asserts, subtreeAdmission }:
{
  construct = [ "a-subtree-route-crosses-a-boundary-by-what-the-route-is" ];
  check = asserts (
    subtreeAdmission.g7 == {
      openRoutes = [ ];
      check = true;
      delivered = [ "loom" ];
      withheld = [
        "bobbin:within:containment"
        "bolt:within:containment"
        "selvage:within:containment+marked"
      ];
    }
    &&
      subtreeAdmission.relation.innermost == {
        bobbin = [ "bobbin" ];
        loom = [ ];
        nBolt = [ "bolt" ];
        nFibre = [ "fibre" ];
        nMix = [
          "selvage"
          "thread"
        ];
        nThread = [ "thread" ];
        nTuft = [ "tuft" ];
      }
  );
}
