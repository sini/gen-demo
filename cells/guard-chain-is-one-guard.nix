# `guard-chain-is-one-guard` — a guard whose whole body is a guard fires as the flat conjunction of the
# two tests: `guardChainNest` and `guardChainFlat` deliver `welt` where `thimble` is present and `bobbin`
# is `damask`, and `null` where it is `faille`; placed, the two key alike. A door node whose door
# returns `mkIf` delivers the `mkIf`'s content where its Boolean holds and `{ }` where it does not (the
# node itself fired, so its value is no `null`), through `instanceOf`, which carries the sources.
{
  asserts,
  genAspects,
  guardChainNest,
  guardChainFlat,
  guardChainDoorNode,
  guardChainCnf,
  guardChainSource,
  guardChainPlaced,
}:
let
  gv = genAspects.mkGuardVocab { };
  both = {
    thimble = "pewter";
    bobbin = "damask";
  };
  one = {
    thimble = "pewter";
    bobbin = "faille";
  };
  doorAt =
    bobbin:
    (genAspects.instanceOf guardChainCnf { } {
      aspect = "basting";
      context = {
        thimble = "pewter";
        inherit bobbin;
      };
      sources = {
        thimble = guardChainSource "pewter";
        bobbin = guardChainSource bobbin;
      };
    } guardChainDoorNode).entry;
in
{
  construct = [ "gen-aspects-guard-chain-is-one-guard" ];
  check = asserts (
    (gv.applyGuard both guardChainNest).description == "welt"
    && gv.applyGuard one guardChainNest == null
    && (gv.applyGuard both guardChainFlat).description == "welt"
    && gv.applyGuard one guardChainFlat == null
    && genAspects.guardKey guardChainPlaced.nest == genAspects.guardKey guardChainPlaced.flat
    && (doorAt "damask").description == "basting-pewter"
    && doorAt "faille" == { }
  );
}
