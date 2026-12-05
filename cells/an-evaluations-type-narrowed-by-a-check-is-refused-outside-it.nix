# `an-evaluations-type-narrowed-by-a-check-is-refused-outside-it` — an-admits-rewrite-through-a-door-is-enforced,
# den-hoag-eval-type-admits-copy-door-reset-c12u3 (ADR-0039, ADR-0025 item 1). An evaluation's own type
# (`(evalModuleTree …).type`, which nixpkgs' `(evalModules …).type` is) narrowed by a check: an `admits` copy through
# `mkOptionType` and through `types.defineType`, nixpkgs' `addCheck`, and a raw `//` copy rewriting its `check`. In
# gen-merge's engine a dropped check is gen's (ADR-0039 "Not covered"), so each refuses a definition the narrowing
# rejects, at the option and as a `listOf` and an `attrsOf` element, and serves one it keeps beside it; at the option an
# empty definition still serves the declared default. gen-merge's threaded fold of an evaluation's type read no
# rewritten check and served the rejected value silently. The evaluation's own type is the control. GEN ENGINE ONLY:
# nixpkgs' `evalModules` rebuilds the addCheck and `//` rows through its own `substSubModules` drop, and a gen door copy
# mounted there is a separate, deferred guarantee, so no row here asserts nixpkgs' engine.
{
  asserts,
  genMerge,
  lib,
}:
let
  gt = genMerge.types;
  hemOf = type: { options.hem = genMerge.mkOption { inherit type; }; };
  read =
    type: v:
    (genMerge.evalModuleTree { } [
      (hemOf type)
      { hem = v; }
    ]).config.hem;
  attempt = x: builtins.tryEval (builtins.deepSeq x x);
  refused = type: v: !(attempt (read type v)).success;
  served =
    type: v: want:
    attempt (read type v) == {
      success = true;
      value = want;
    };
  selvage =
    (genMerge.evalModuleTree { } [
      {
        options.weft = genMerge.mkOption {
          type = gt.int;
          default = 0;
        };
      }
    ]).type;
  notFive = v: !(builtins.isAttrs v) || (v.weft or 0) != 5;
  narrowed = [
    (genMerge.mkOptionType (selvage // { admits = notFive; }))
    (lib.types.addCheck selvage notFive)
    (gt.defineType (selvage // { admits = notFive; }))
    (selvage // { check = v: selvage.check v && notFive v; })
  ];
  # the type at a position, with the value placed there
  positions = [
    {
      w = t: t;
      v = x: x;
    }
    {
      w = gt.listOf;
      v = x: [ x ];
    }
    {
      w = gt.attrsOf;
      v = x: { bobbin = x; };
    }
  ];
  holds =
    t:
    lib.all (
      p:
      refused (p.w t) (p.v { weft = 5; })
      && served (p.w t) (p.v { weft = 2; }) (p.v { weft = 2; })
      && served (p.w selvage) (p.v { weft = 5; }) (p.v { weft = 5; })
    ) positions
    &&
      attempt (genMerge.evalModuleTree { } [ (hemOf t) ]).config.hem == {
        success = true;
        value = {
          weft = 0;
        };
      };
in
{
  construct = [ "an-admits-rewrite-through-a-door-is-enforced" ];
  check = asserts (lib.all holds narrowed);
}
