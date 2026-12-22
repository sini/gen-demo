# `a-projection-leaves-the-dead-nested-lint-to-inspection` — a delivery `project` over a registry
# holding a nested aspect no node reaches, whose only class value throws when forced, projects
# exactly as the registry without it: projection reads `projectionFacts`, which never runs the
# registry-wide dead-nested lint, so the unreached nested class value is never read. The control is
# explicit inspection: `graphFacts` over the same registry runs the lint, which forces that value, so a
# clean projection is a skipped lint, not a dead fixture. Red where `project` lints implicitly.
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
    nested:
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
        // nested;
      }
    ]).config;
  poisonedConfig = configWith {
    ruche.deep.nixos = throw "gen-demo: an unreached nested aspect's class value was forced";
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
  construct = [ "a-projection-leaves-the-dead-nested-lint-to-inspection" ];
  check = asserts (
    poisoned.success
    && clean.success
    && poisoned.value == clean.value
    &&
      poisoned.value == {
        nodes = [ "bodkin" ];
        nixos = 1;
      }
    # the control: explicit inspection runs the lint, and the lint forces the nested class value
    && !(builtins.tryEval (
      builtins.deepSeq (genAspects.graphFacts cnf poisonedConfig.aspects).deadNested null
    )).success
  );
}
