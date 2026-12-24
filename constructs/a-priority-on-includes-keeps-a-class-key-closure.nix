# ── a priority on `includes` keeps a class-key closure. gen-rules' loader lifts a class-key closure
# over `bobbin` (`hem.couching = { bobbin, ... }: …`) to a door node, and that node stands in the
# lifted carrier of the table the framework mounts inside the aspect, never in `includes`. So an author's
# `mkForce` on `includes` in the same definition, or `mkDefault` on it in another, ranks only the
# authored includes: `hem` delivers the included `binding`'s stitches and the closure's at every
# thimble supplying a bobbin, and the included content alone at the one that does not. Each shape is
# read with no bit (gen-aspects reads the carrier everywhere) and with the loader's bit (`hasLiftOf`).
{
  genRules,
  genAspects,
  genDelivery,
  genMerge,
  inputs,
}:
let
  D = [
    "thimble"
    "bobbin"
  ];
  cnf0 = {
    nodeKinds = D;
    keySemantics.couching.category = "class";
    moduleArgs = {
      config = true;
      pkgs = true;
    };
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  t = genMerge.types;
  src = k: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: k);
  bobbinOf = {
    pewter = "spool";
    damask = "reel";
  };
  thimbles = [
    "pewter"
    "damask"
    "faille"
  ];
  members = [ "hem" ];
  deliver =
    withBit: decls:
    let
      load =
        i:
        genRules.defunctionalize {
          cnf = cnf0;
          declared = D;
          key = "gen-demo:a-priority-on-includes-keeps-a-class-key-closure:${toString i}";
          lambdasPath = [ "lambdas" ];
          aspectPaths = [ [ "aspects" ] ];
        };
      lowered = builtins.genList (i: load i (builtins.elemAt decls i)) (builtins.length decls);
      cnf =
        if withBit then
          cnf0
          // {
            hasLift = genRules.hasLiftOf {
              cnf = cnf0;
              aspectPaths = [ [ "aspects" ] ];
            } lowered;
          }
        else
          cnf0;
      values =
        (genMerge.evalModuleTree { } (
          [
            ((genAspects.mkAspectSchema cnf).mkAspectModule { })
            { options.lambdas = genRules.lambdas; }
            {
              options.thimbles = genMerge.mkOption {
                type = t.attrsOf t.raw;
                default = { };
              };
              config.thimbles = builtins.listToAttrs (
                map (n: {
                  name = n;
                  value.aspects = members;
                }) thimbles
              );
            }
          ]
          ++ lowered
        )).config;
      cnfR = cnf0 // {
        ref = genRules.mkApply {
          inherit (values) lambdas;
          cnf = cnf0;
          declared = D;
        };
      };
      instances =
        genAspects.instancesFor cnfR values.aspects
          {
            suppliers = builtins.listToAttrs (
              map (n: {
                name = src n;
                value = {
                  thimble = n;
                }
                // (if bobbinOf ? ${n} then { bobbin = bobbinOf.${n}; } else { });
              }) thimbles
            );
            containment = { };
          }
          (
            builtins.listToAttrs (
              map (n: {
                name = n;
                value = {
                  inherit members;
                  sources = {
                    thimble = src n;
                  }
                  // (if bobbinOf ? ${n} then { bobbin = src n; } else { });
                };
              }) thimbles
            )
          );
      projection = genDelivery.project {
        selectNodes = v: v.thimbles;
        inherit instances;
      } cnfR values;
      stitchesAt =
        n:
        (genMerge.evalModuleTree { } (
          [ { freeformType = t.lazyAttrsOf t.anything; } ] ++ (projection.nodes.${n}.classes.couching or [ ])
        )).config.stitches or [ ];
    in
    builtins.listToAttrs (
      map (n: {
        name = n;
        value = stitchesAt n;
      }) thimbles
    );
  binding = {
    description = "binding";
    couching.stitches = [ "binding" ];
  };
  closure = { bobbin, ... }: { stitches = [ "hem-${bobbin}" ]; };
  # `includes = mkForce [ binding ]` beside the closure, one definition
  forced = [
    {
      aspects.hem = {
        includes = genMerge.mkForce [ binding ];
        couching = closure;
      };
    }
  ];
  # `includes = mkDefault [ binding ]` in one definition, the closure in another
  defaulted = [
    { aspects.hem.includes = genMerge.mkDefault [ binding ]; }
    { aspects.hem.couching = closure; }
  ];
in
{
  forcedInclude = deliver false forced;
  forcedIncludeWithBit = deliver true forced;
  defaultedInclude = deliver false defaulted;
  defaultedIncludeWithBit = deliver true defaulted;
}
