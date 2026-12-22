# `an-unreached-aspects-class-value-is-never-forced` — a delivery `project` over a registry holding an
# aspect no node reaches, whose only class value throws when forced, projects exactly as the registry
# without it: the unreached class value is never read, so it is "evaluated only when the consuming
# evaluation imports it" (gen-aspects' class-content contract). The throw IS reachable when the value
# is read (the control), so a clean projection is an unread value, not a dead fixture.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
}:
let
  cnf = {
    nodeKinds = [ "spindle" ];
    keySemantics.nixos.category = "class";
    moduleArgs = {
      config = true;
      lib = true;
    };
  };
  configWith =
    unreached:
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        options.spindles = genMerge.mkOption {
          type = genMerge.types.attrsOf genMerge.types.raw;
          default = { };
        };
        config.spindles.bodkin.aspects = [ "selvage" ];
      }
      {
        config.aspects = {
          selvage.nixos = { };
        }
        // unreached;
      }
    ]).config;
  poisonedConfig = configWith {
    ruche.nixos = throw "gen-demo: an unreached aspect's class value was forced";
  };
  read =
    config:
    let
      p = genDelivery.project { selectNodes = v: v.spindles; } cnf config;
      r = {
        nodes = builtins.attrNames p.nodes;
        nixos = builtins.length p.nodes.bodkin.classes.nixos;
      };
    in
    builtins.tryEval (builtins.deepSeq r r);
  poisoned = read poisonedConfig;
  clean = read (configWith { });
in
{
  construct = [ "an-unreached-aspects-class-value-is-never-forced" ];
  check = asserts (
    poisoned.success
    && clean.success
    && poisoned.value == clean.value
    &&
      poisoned.value == {
        nodes = [ "bodkin" ];
        nixos = 1;
      }
    # the control: the unreached class value throws when it is read
    && !(builtins.tryEval (builtins.seq poisonedConfig.aspects.ruche.nixos null)).success
  );
}
