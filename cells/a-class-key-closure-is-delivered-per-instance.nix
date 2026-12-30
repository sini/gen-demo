# `a-class-key-closure-is-delivered-per-instance` — a class-key closure over `bobbin` and a closure at
# an include position, both lowered by gen-rules to guards placed at `hem`'s include positions, are
# each a node with a local site edge, delivered through `instancesFor` and `project` per thimble:
# `pewter` (bobbin `spool`) and `damask` (`reel`) receive their own, `faille` (no bobbin) none.
# Before, `project` refused both placements as sealed. `welt`'s class-key `{ config, bobbin ? null, ... }:`
# reads the declared `bobbin`, so it is a closure too, delivered with each thimble's bobbin or its default.
# An aspect defined twice through `mkMerge`, static content and a `{ bobbin, config, pkgs, ... }:`
# class-key closure: each thimble receives the content, and the closure only where a bobbin is supplied.
# Three definition sites merged (a class-key module function, a class-key closure over `bobbin`, `config`
# and `pkgs`, and a list-valued function at a channel key): delivered per thimble, the channel read by
# applying it; with the first written `{ ... }:` it is a class module beside the closure, delivered alike.
# A REQUIRED coordinate absent: `bobbin` stands in the list `nodeKinds`, so it is a node kind, and
# `{ bobbin, config, ... }` at a class key is a fan over no bobbin at `faille`: it gives nothing there, and
# `faille` still receives `seam`. The same closure in a fired body (`w = { ... }: { couching = …; }`) gives
# the same answer. An argument (a name declared `false`) that is absent is the cell
# `a-class-module-missing-an-argument-refuses-where-it-reads-it`.

{
  asserts,
  classKeyClosure,
  classKeyClosureSlotControl,
  mergedClassKeyClosure,
  mergedThreeSites,
  mergedThreeSitesOpen,
  requiredAbsent,
  requiredAbsentFired,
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
    &&
      mergedClassKeyClosure.stitches == {
        pewter = [
          "mh"
          "mh-spool-loom"
        ];
        damask = [
          "mh"
          "mh-reel-loom"
        ];
        faille = [ "mh" ];
      }
    &&
      mergedThreeSites.stitches == {
        pewter = [
          "mh3-static"
          "mh3-spool-loom"
        ];
        damask = [
          "mh3-static"
          "mh3-reel-loom"
        ];
        faille = [ "mh3-static" ];
      }
    &&
      builtins.mapAttrs
        (thimble: bobbin: mergedThreeSites.aspect.spool-claims { inherit thimble bobbin; })
        {
          pewter = "spool";
          damask = "reel";
        } == {
        pewter = [ "claim-spool" ];
        damask = [ "claim-reel" ];
      }
    && mergedThreeSitesOpen.stitches == mergedThreeSites.stitches
    &&
      classKeyClosureSlotControl.stitches == {
        pewter = [ "welt-spool" ];
        damask = [ "welt-reel" ];
        faille = [ "welt-none" ];
      }
    &&
      requiredAbsent.stitches == {
        pewter = [
          "seam"
          "hem-spool"
        ];
        damask = [
          "seam"
          "hem-reel"
        ];
        faille = [ "seam" ];
      }
    && builtins.all (s: s.kind == "local") requiredAbsent.sites
    &&
      requiredAbsentFired.stitches.pewter == [
        "seam"
        "w-spool"
      ]
    && requiredAbsentFired.stitches.faille == [ "seam" ]
  );
}
