{
  asserts,
  genAspects,
  genRules,
  genMerge,
  genDelivery,
  inputs,
  lib,
}:
let
  source = host: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: host);
  byHost = f: lib.genAttrs [ "pewter" "damask" ] f;
  thread = mark: {
    name = "thread";
    cloth.marks = [ mark ];
  };
  check =
    loaded:
    let
      declared = [ "host" ];
      cnf = {
        nodeKinds = declared;
        keySemantics.cloth.category = "class";
        aspectModules = lib.optional loaded (genRules.lambdasMount "lambdas");
      };
      program = {
        aspects.a.includes = [ (thread "warp") ];
        aspects.b.includes = [ (thread "warp") ];
        aspects.c.includes = [ (thread "weft") ];
      };
      values =
        (genMerge.evalModuleTree { } [
          ((genAspects.mkAspectSchema cnf).mkAspectModule { })
          { options.lambdas = genRules.lambdas; }
          (
            if loaded then
              genRules.defunctionalize {
                inherit cnf declared;
                key = "one-thread";
                lambdasPath = [ "lambdas" ];
                aspectPaths = [ [ "aspects" ] ];
              } program
            else
              program
          )
        ]).config;
      firing =
        cnf
        // lib.optionalAttrs loaded {
          ref = genRules.mkApply {
            inherit cnf declared;
            inherit (values) lambdas;
          };
        };
      members = {
        pewter = [
          "a"
          "b"
        ];
        damask = [
          "b"
          "c"
        ];
      };
      p = genDelivery.project {
        selectNodes =
          _:
          byHost (h: {
            aspects = members.${h};
          });
        instances =
          genAspects.instancesFor firing values.aspects
            {
              suppliers = lib.listToAttrs (
                map (h: lib.nameValuePair (source h) { host = h; }) (lib.attrNames members)
              );
              containment = { };
              cuts = { };
            }
            (
              byHost (h: {
                members = members.${h};
                sources.host = source h;
              })
            );
      } firing values;
      marks =
        modules:
        lib.sort lib.lessThan
          (genMerge.evalModuleTree { } (
            [
              {
                options.marks = genMerge.mkOption {
                  type = genMerge.types.listOf genMerge.types.str;
                  default = [ ];
                };
              }
            ]
            ++ modules
          )).config.marks;
    in
    byHost (
      h:
      let
        g = p.membershipGraph.${h};
      in
      {
        asked = marks (
          lib.concatMap (
            k:
            let
              v = (g.itemAt k).entry.cloth or null;
            in
            lib.optional (v != null) v
          ) (lib.attrNames g.items)
        );
        built = marks p.nodes.${h}.classes.cloth;
      }
    );
  answers = xs: {
    asked = xs;
    built = xs;
  };
  expected = {
    pewter = answers [ "warp" ];
    damask = answers [
      "warp"
      "weft"
    ];
  };
in
{
  construct = [ "one-thread-keeps-its-place" ];
  check = asserts (check false == expected && check true == expected);
}
