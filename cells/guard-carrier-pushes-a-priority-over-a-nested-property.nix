# `guard-carrier-pushes-a-priority-over-a-nested-property` — a plain definition beside a guard record
# holds a priority over a property at nested aspect keys (`mkForce (mkIf true …)`, `mkForce (mkMerge …)`).
# gen-merge's override strip keeps the inner property, and the carrier's nested position now reads each
# winner as a submodule does: the leftover property is pushed down onto the winner's keys, and each key's
# own fold decides its condition and priority. Before, the leftover marker was read as data, so `_type`,
# `condition` and `content` (or `contents`) were served as nested keys at rc 0, and `mkIf false` under a
# priority served the raw marker. Fired and quiet are both read: the plain definition alone is pushed down
# the same way. Control: a `mkDefault (mkIf true …)` beside a plain definition of the same key loses to it.
{
  asserts,
  genAspects,
  genMerge,
}:
let
  gv = genAspects.mkGuardVocab { };
  always = gv.vocab.always;
  never = gv.vocab.whenEq [ "thimble" "name" ] "blade";
  fire =
    defs:
    gv.applyGuard { thimble.name = "cortex"; }
      (genMerge.evalModuleTree { } (
        [
          { options.aspects = (genAspects.mkAspectSchema { }).mkAspectOption { }; }
        ]
        ++ map (d: { aspects.dup = d; }) defs
      )).config.aspects.dup;
  ok = v: (builtins.tryEval (builtins.deepSeq v true)).success;
  plain = {
    sleeve = genMerge.mkForce (genMerge.mkIf true { description = "sleeve"; });
    collar = genMerge.mkDefault (genMerge.mkIf true { description = "collar-default"; });
    hem = genMerge.mkForce (genMerge.mkIf false { description = "hem"; });
    cuff = genMerge.mkForce (
      genMerge.mkMerge [
        { description = "cuff"; }
        { seam.description = "seam"; }
      ]
    );
  };
  second.collar.description = "collar-plain";
  pushed =
    a:
    builtins.attrNames a.sleeve == [ "description" ]
    && a.sleeve.description == "sleeve"
    &&
      builtins.attrNames a.cuff == [
        "description"
        "seam"
      ]
    && a.cuff.description == "cuff"
    && a.cuff.seam.description == "seam"
    && !(ok a.hem)
    && a.collar.description == "collar-plain";
in
{
  construct = [ "a-guard-carrier-pushes-a-priority-over-a-property-down-onto-its-nested-keys" ];
  check = asserts (
    pushed (fire [
      (always { description = "coat"; })
      plain
      second
    ])
    && pushed (fire [
      (never { description = "coat"; })
      plain
      second
    ])
  );
}
