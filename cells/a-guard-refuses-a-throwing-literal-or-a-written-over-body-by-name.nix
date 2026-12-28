# `a-guard-refuses-a-throwing-literal-or-a-written-over-body-by-name` — a guard whose term holds a value
# that throws, alone or at a nested aspect key, and a `//` copy that writes a plain body over a checked
# guard, are each refused catchably where the guard fires. Before, the first aborted past `tryEval` on a
# null message (`cannot coerce null to a string`) and the second on a missing `__bodyTerm`, so this
# cell's evaluation itself aborted. The by-name half is `ci/refusals/`. Control: the same guard over a
# plain literal fires and serves its body.
{
  asserts,
  genAspects,
  genMerge,
}:
let
  gv = genAspects.mkGuardVocab { };
  tree =
    defs:
    (genMerge.evalModuleTree { } (
      [
        { options.aspects = (genAspects.mkAspectSchema { }).mkAspectOption { }; }
      ]
      ++ defs
    )).config.aspects;
  fire = gv.applyGuard { thimble.name = "cortex"; };
  named = v: genAspects.guard (genAspects.pred.eq [ "thimble" "name" ] v) { description = "hem"; };
  ok = v: (builtins.tryEval (builtins.deepSeq v true)).success;
  lone = fire (tree [ { aspects.dup = named (throw "T"); } ]).dup;
  nested = fire (tree [ { aspects.dup.sleeve = named (throw "T"); } ]).dup.sleeve;
  control = fire (tree [ { aspects.dup = named "cortex"; } ]).dup;
  copied =
    fire
      (tree [
        {
          aspects.dup = genAspects.guard (genAspects.pred.eq [ "thimble" "name" ] "cortex") {
            description = "hem";
            sleeve = genAspects.guard (genAspects.pred.has "thimble") { description = "cuff"; };
          };
        }
        (
          { config, ... }:
          {
            aspects.tuck = config.aspects.dup // {
              body = {
                description = "tuck";
              };
            };
          }
        )
      ]).tuck;
in
{
  construct = [ "a-guard-refuses-a-throwing-literal-or-a-written-over-body-by-name" ];
  check = asserts (
    !(ok lone) && !(ok nested) && !(ok copied) && ok control && control.description == "hem"
  );
}
