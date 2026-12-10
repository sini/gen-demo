# `a-subtree-route-crosses-a-boundary-by-what-the-route-is` — G3, isolation. On G1's open route, nTuft (inside the marked selvage) and nMix (one innermost
# entity in it) are absent, and selvage is withheld by `marked`. Red if `marked` is read as a boundary
# only (nMix and nTuft delivered, nothing withheld).
{ asserts, subtreeAdmission }:
{
  construct = [ "a-subtree-route-crosses-a-boundary-by-what-the-route-is" ];
  check = asserts (
    !(builtins.elem "nTuft" subtreeAdmission.g1.delivered)
    && !(builtins.elem "nMix" subtreeAdmission.g1.delivered)
    && subtreeAdmission.g1.withheld == [ "selvage:across:marked" ]
  );
}
