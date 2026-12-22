# `a-class-key-closure-is-delivered-per-instance` — a class-key closure over `bobbin` and a closure at
# an include position, both lowered by gen-rules to guards placed at `hem`'s include positions, are
# each a node with a local site edge, delivered through `instancesFor` and `project` per thimble:
# `pewter` (bobbin `spool`) and `damask` (`reel`) receive their own, `faille` (no bobbin) none.
# Before, `project` refused both placements as sealed. CONTROL: a class-key module function with
# `bobbin` defaulted beside `config` is a module slot, never lifted, so its realization refuses.

{
  asserts,
  classKeyClosure,
  classKeyClosureSlotControl,
}:

{
  construct = [ "a-class-key-closure-is-delivered-per-instance" ];
  check = asserts (
    classKeyClosure.stitches == {
      pewter = [
        "hem-spool"
        "hem-inline-spool"
      ];
      damask = [
        "hem-reel"
        "hem-inline-reel"
      ];
      faille = [ ];
    }
    && builtins.all (s: s.kind == "local") classKeyClosure.sites
    && builtins.length classKeyClosure.sites == 2
    && !(builtins.tryEval (builtins.deepSeq classKeyClosureSlotControl.stitches.pewter null)).success
  );
}
