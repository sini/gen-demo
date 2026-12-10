# `a-subtree-route-crosses-a-boundary-by-what-the-route-is` — G2, the #694 control. nBolt → nBolt: the root binds bolt, so the route walks `within`, which
# every containment entity withholds: only nBolt is gathered, and thread is named. Red if every route walks
# `across` (nBolt nThread nFibre).
{ asserts, subtreeAdmission }:
{
  construct = [ "a-subtree-route-crosses-a-boundary-by-what-the-route-is" ];
  check = asserts (
    subtreeAdmission.g2 == {
      openRoutes = [ ];
      check = true;
      delivered = [ "nBolt" ];
      withheld = [ "thread:within:containment" ];
    }
  );
}
