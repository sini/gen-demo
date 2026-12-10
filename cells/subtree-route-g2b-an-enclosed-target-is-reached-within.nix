# `a-subtree-route-crosses-a-boundary-by-what-the-route-is` — G2b, the receiver conjunct. loom → nBolt: the target binds bolt, so the open root walks
# `within` and gathers loom alone; bobbin, bolt and selvage are named. Red if only the root decides
# (loom bobbin nBolt nThread nFibre).
{ asserts, subtreeAdmission }:
{
  construct = [ "a-subtree-route-crosses-a-boundary-by-what-the-route-is" ];
  check = asserts (
    subtreeAdmission.g2b == {
      openRoutes = [ ];
      check = true;
      delivered = [ "loom" ];
      withheld = [
        "bobbin:within:containment"
        "bolt:within:containment"
        "selvage:within:containment+marked"
      ];
    }
  );
}
