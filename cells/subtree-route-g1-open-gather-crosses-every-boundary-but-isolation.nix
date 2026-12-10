# `a-subtree-route-crosses-a-boundary-by-what-the-route-is` — G1 (den-hoag-esbvg). loom → loom: neither root nor target binds an entity, so the route is OPEN,
# walks `across` from the top and gathers loom, bobbin, nBolt, nThread and nFibre (realized last-first);
# the marked selvage is withheld, named `marked`. Red if the subtree form is refused (gen-delivery main) or
# if the route walks `within`.
{ asserts, subtreeAdmission }:
{
  construct = [ "a-subtree-route-crosses-a-boundary-by-what-the-route-is" ];
  check = asserts (
    subtreeAdmission.g1 == {
      openRoutes = [ "loom/gather" ];
      check = true;
      delivered = [
        "nFibre"
        "nThread"
        "nBolt"
        "bobbin"
        "loom"
      ];
      withheld = [ "selvage:across:marked" ];
    }
  );
}
