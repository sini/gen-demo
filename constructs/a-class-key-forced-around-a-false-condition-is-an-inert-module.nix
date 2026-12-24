# One aspect, `welt`, whose class key `selvage` is defined only as `mkForce (mkIf false m)`: the override wins, and its
# content, the false condition, is the class value. Importing it defines nothing, so the evaluation that reads it serves
# its defaults; the override still drops a live definition beside it. The same holds with a guard on the aspect, fired.
{
  genAspects,
  genMerge,
}:
let
  cnf.keySemantics.selvage.category = "class";
  schema = genAspects.mkAspectSchema cnf;
  welt =
    defs:
    (genMerge.evalModuleTree { } (
      [
        { options.schema = schema.schemaOption; }
        (schema.mkAspectModule { })
      ]
      ++ map (d: { aspects.welt = d; }) ([ { } ] ++ defs)
    )).config.aspects.welt;
  guarded = genAspects.guard (genAspects.pred.has "thimble") { selvage.basting = 1; };
  fired = (genAspects.mkGuardVocab cnf).applyGuard { thimble.name = "pewter"; };
  # The class value imported, as a class's evaluation imports it: `absent` where the aspect delivers no module.
  imported =
    v:
    if v == null then
      "absent"
    else
      (genMerge.evalModuleTree { } [
        {
          options.gusset = genMerge.mkOption {
            type = genMerge.types.listOf genMerge.types.str;
            default = [ "default" ];
          };
          options.basting = genMerge.mkOption {
            type = genMerge.types.int;
            default = 0;
          };
        }
        v
      ]).config.gusset;
  quiet = genMerge.mkForce (genMerge.mkIf false { gusset = [ "quiet" ]; });
  live = {
    gusset = [ "live" ];
  };
in
{
  quietClassKey = {
    plain = imported (welt [ { selvage = quiet; } ]).selvage;
    besideLive =
      imported
        (welt [
          { selvage = quiet; }
          { selvage = live; }
        ]).selvage;
    guarded =
      imported
        (fired (welt [
          { selvage = quiet; }
          guarded
        ])).selvage;
    guardedBesideLive =
      imported
        (fired (welt [
          { selvage = quiet; }
          { selvage = live; }
          guarded
        ])).selvage;
    # the control: a false condition alone defines nothing at the key, and the live definition beside it is served
    conditionOnly =
      imported
        (welt [ { selvage = genMerge.mkIf false { gusset = [ "quiet" ]; }; } ]).selvage;
    conditionBesideLive =
      imported
        (welt [
          { selvage = genMerge.mkIf false { gusset = [ "quiet" ]; }; }
          { selvage = live; }
        ]).selvage;
  };
}
