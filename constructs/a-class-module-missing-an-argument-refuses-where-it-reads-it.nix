# ── a name the framework declares an ARGUMENT, asked for by a class module where nobody supplies it.
# `nodeKinds = { thimble = true; bobbin = true; chalk = false; }`: a kind is something to fan over, so a
# missing one gives nothing (`a-class-key-closure-is-delivered-per-instance`); an argument is a value a
# module is handed, so the module is delivered and the refusal waits at the place that reads it.
{
  genRules,
  genAspects,
  genDelivery,
  genMerge,
  inputs,
}:
let
  nodeKinds = {
    thimble = true;
    bobbin = true;
    chalk = false;
  };
  D = builtins.attrNames nodeKinds;
  cnf = {
    inherit nodeKinds;
    keySemantics.couching.category = "class";
    moduleArgs.config = true;
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  t = genMerge.types;
  src = k: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: k);
  deliver =
    aspects:
    let
      members = builtins.attrNames aspects;
      values =
        (genMerge.evalModuleTree { } [
          ((genAspects.mkAspectSchema cnf).mkAspectModule { })
          { options.lambdas = genRules.lambdas; }
          (genRules.defunctionalize {
            inherit cnf;
            declared = D;
            key = "gen-demo:a-class-module-missing-an-argument-refuses-where-it-reads-it";
            lambdasPath = [ "lambdas" ];
            aspectPaths = [ [ "aspects" ] ];
          } { inherit aspects; })
        ]).config;
      cnfR = cnf // {
        ref = genRules.mkApply {
          inherit (values) lambdas;
          inherit cnf;
          declared = D;
        };
      };
      projection = genDelivery.project {
        selectNodes = _: { faille.aspects = members; };
        instances =
          genAspects.instancesFor cnfR values.aspects
            {
              suppliers.${src "faille"}.thimble = "faille";
              containment = { };
              cuts = { };
            }
            {
              faille = {
                inherit members;
                sources.thimble = src "faille";
              };
            };
      } cnfR values;
    in
    (genMerge.evalModuleTree { } (
      [ { freeformType = t.lazyAttrsOf t.anything; } ]
      ++ (projection.nodes.faille.classes.couching or [ ])
    )).config;
  hem = {
    couching =
      { chalk, config, ... }:
      {
        stitches = [ "hem" ];
        hue = chalk;
      };
    includes = [ ({ chalk, ... }: { couching.stitches = [ "inline-${chalk}" ]; }) ];
  };
  seam.couching.stitches = [ "seam" ];
in
{
  classArgumentAbsent = {
    plain = deliver { inherit hem seam; };
    fired = deliver {
      inherit seam;
      hem = { thimble, ... }: hem;
    };
  };
}
