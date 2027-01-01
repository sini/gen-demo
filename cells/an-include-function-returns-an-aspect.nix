# A function in an include list gives an aspect. A reference that it gives in place of one is refused by name; written in
# the `includes` of what it gives, each host gets its own.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
  genRules,
  inputs,
}:
let
  hosts = [
    "pewter"
    "damask"
  ];
  byHost =
    f:
    builtins.listToAttrs (
      map (host: {
        name = host;
        value = f host;
      }) hosts
    );
  source = host: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: host);
  declared = [ "host" ];
  cnf = {
    nodeKinds = declared;
    keySemantics.couching.category = "class";
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  ref =
    name:
    genAspects.keyRef {
      origin = [ ];
      path = [ name ];
    };
  deliver =
    select:
    let
      values =
        (genMerge.evalModuleTree { } [
          ((genAspects.mkAspectSchema cnf).mkAspectModule { })
          { options.lambdas = genRules.lambdas; }
          (genRules.defunctionalize
            {
              inherit cnf declared;
              key = "gen-demo:an-include-function-returns-an-aspect";
              lambdasPath = [ "lambdas" ];
              aspectPaths = [ [ "aspects" ] ];
            }
            {
              aspects.hem.includes = [ ({ host, ... }: select host) ];
              aspects.silver.couching.stitch = "silver";
              aspects.blue.couching.stitch = "blue";
            }
          )
        ]).config;
      firing = cnf // {
        ref = genRules.mkApply {
          inherit cnf declared;
          inherit (values) lambdas;
        };
      };
      instances =
        genAspects.instancesFor firing values.aspects
          {
            suppliers = builtins.listToAttrs (
              map (host: {
                name = source host;
                value = { inherit host; };
              }) hosts
            );
            containment = { };
            cuts = { };
          }
          (
            byHost (host: {
              members = [ "hem" ];
              sources.host = source host;
            })
          );
      projection = genDelivery.project {
        inherit instances;
        selectNodes =
          _:
          byHost (_: {
            aspects = [ "hem" ];
          });
      } firing values;
    in
    byHost (
      host:
      (genMerge.evalModuleTree { } (
        [
          {
            options.stitch = genMerge.mkOption {
              type = genMerge.types.str;
              default = "absent";
            };
          }
        ]
        ++ (projection.nodes.${host}.classes.couching or [ ])
      )).config.stitch
    );
  target = host: if host == "pewter" then "silver" else "blue";
  bare = deliver (host: ref (target host));
  served = deliver (host: {
    includes = [ (ref (target host)) ];
  });
  missing = deliver (host: {
    includes = [ (ref (if host == "pewter" then "absent" else "blue")) ];
  });
  refused = value: !(builtins.tryEval (builtins.deepSeq value true)).success;
in
{
  construct = [ "an-include-function-returns-an-aspect" ];
  check = asserts (
    served == {
      pewter = "silver";
      damask = "blue";
    }
    && refused bare.pewter
    && refused bare.damask
    && refused missing.pewter
  );
}
