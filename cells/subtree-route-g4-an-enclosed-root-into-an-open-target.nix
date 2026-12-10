# `a-subtree-route-crosses-a-boundary-by-what-the-route-is` — G4, the root conjunct. nBolt → loom: the root binds bolt, so the route walks `within` and
# gathers nBolt alone. Red if only the target decides (nBolt nThread nFibre).
{ asserts, subtreeAdmission }:
{
  construct = [ "a-subtree-route-crosses-a-boundary-by-what-the-route-is" ];
  check = asserts (
    subtreeAdmission.g4 == {
      openRoutes = [ ];
      check = true;
      delivered = [ "nBolt" ];
      withheld = [ "thread:within:containment" ];
    }
  );
}
