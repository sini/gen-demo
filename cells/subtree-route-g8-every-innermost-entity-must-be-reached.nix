# `a-subtree-route-crosses-a-boundary-by-what-the-route-is` — G8, intersection (ADR-0026). nMix's innermost entities are thread (reached) and selvage
# (withheld), so G1's open route does not gather it. Red if one reached innermost entity suffices (union:
# nMix delivered, carrying content across the isolated selvage).
{ asserts, subtreeAdmission }:
{
  construct = [ "a-subtree-route-crosses-a-boundary-by-what-the-route-is" ];
  check = asserts (
    !(builtins.elem "nMix" subtreeAdmission.g1.delivered)
    &&
      subtreeAdmission.projected.innermost.nMix == [
        "selvage"
        "thread"
      ]
  );
}
