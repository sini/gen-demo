# `a-plain-body-over-a-checked-guard-is-refused` — a guard placed at an aspect position is checked once
# and handed on as it is. `basting` is a `//` copy of the placed `welt` with a plain set written over
# its body: that set was never checked and is no guard term, so firing `basting` is refused, catchably.
# Controls: `welt` itself fires, its nested guard included; a `//` copy that leaves the body alone fires
# as `welt` does; and the plain set handed to `guard` anew fires. Red where the copy reaches its firing:
# the missing term ends in an abort `tryEval` does not catch.
{
  asserts,
  genAspects,
  genMerge,
}:
let
  cnf.keySemantics.nixos.category = "class";
  inherit (genAspects) guard pred;
  onPewter = guard (pred.eq [ "thimble" "name" ] "pewter");
  plain = {
    nixos.stitch = "plain";
  };
  placed =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        aspects.welt = onPewter {
          description = "welt";
          seam = guard (pred.has "thimble") { description = "seam"; };
        };
      }
      { aspects.anew = onPewter plain; }
      (
        { config, ... }:
        {
          aspects.basting = config.aspects.welt // {
            body = plain;
          };
          aspects.copy = config.aspects.welt // { };
        }
      )
    ]).config.aspects;
  fire = (genAspects.mkGuardVocab cnf).applyGuard { thimble.name = "pewter"; };
  answers = v: (builtins.tryEval (builtins.seq v true)).success;
in
{
  construct = [ "a-plain-body-over-a-checked-guard-is-refused" ];
  check = asserts (
    (fire placed.welt).description == "welt"
    && (fire placed.copy).description == "welt"
    && answers (fire placed.anew).nixos
    && !(answers (fire placed.basting))
  );
}
