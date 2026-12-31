# ── a part reads the argument of the entity it was asked for. gen-aspects' `instancesFor` takes the entity
# graph as `containment`: `pewter` holds `spool` and `reel`, `damask` holds `skein`; each record declares
# its own arguments (`tension`). `hem` is a function of the bobbin whose `includes` hold a function of the
# tension. A thimble that lists `hem` reaches it once per bobbin below it, and the tension is the
# thimble's own; what a bobbin declares is read by what the bobbin itself lists. A module written at the
# class key is content of the class: it is delivered where the tension is missing too, and only reading
# the tension there is refused.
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
    "tension"
  ];
  cnf = {
    nodeKinds = {
      thimble = true;
      bobbin = true;
      tension = false;
    };
    keySemantics.couching.category = "class";
    moduleArgs.config = true;
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  t = genMerge.types;
  src = kind: k: inputs.gen.lib.substrate.identity.hashIdentity kind [ "name" ] (_: k);
  entities = {
    pewter = {
      key = "thimble";
      parent = null;
      tension = "taut";
    };
    spool = {
      key = "bobbin";
      parent = "pewter";
      tension = "slack";
    };
    reel = {
      key = "bobbin";
      parent = "pewter";
    };
    damask = {
      key = "thimble";
      parent = null;
    };
    skein = {
      key = "bobbin";
      parent = "damask";
      tension = "slack";
    };
  };
  own =
    n: if entities.${n} ? tension then { tension = src "tension" entities.${n}.tension; } else { };
  # a node binds its own entity and argument over those of the entities that contain it
  sourcesOf =
    n:
    (if entities.${n}.parent == null then { } else sourcesOf entities.${n}.parent)
    // {
      ${entities.${n}.key} = src "entity" n;
    }
    // own n;
  asking = [
    "pewter"
    "spool"
    "damask"
  ];
  members = [ "hem" ];
  overAsking =
    f:
    builtins.listToAttrs (
      map (name: {
        inherit name;
        value = f name;
      }) asking
    );
  values =
    (genMerge.evalModuleTree { } [
      ((genAspects.mkAspectSchema cnf).mkAspectModule { })
      {
        options.lambdas = genRules.lambdas;
        options.askers = genMerge.mkOption { type = t.attrsOf t.raw; };
        config.askers = overAsking (_: {
          aspects = members;
        });
      }
      (genRules.defunctionalize
        {
          inherit cnf;
          declared = D;
          key = "gen-demo:a-part-reads-the-argument-of-the-entity-it-was-asked-for";
          lambdasPath = [ "lambdas" ];
          aspectPaths = [ [ "aspects" ] ];
        }
        {
          aspects.hem =
            { bobbin, ... }:
            {
              couching.stitches = [ "hem-${bobbin}" ];
              includes = [
                ({ tension, ... }: { couching.stitches = [ "${bobbin}-${tension}" ]; })
                {
                  couching =
                    { tension, config, ... }:
                    {
                      stitches = [ "seam-${bobbin}" ];
                      gauge = [ tension ];
                    };
                }
              ];
            };
        }
      )
    ]).config;
  cnfR = cnf // {
    ref = genRules.mkApply {
      inherit (values) lambdas;
      inherit cnf;
      declared = D;
    };
  };
  instances =
    genAspects.instancesFor cnfR values.aspects
      {
        suppliers =
          builtins.foldl' (acc: n: acc // { ${src "entity" n}.${entities.${n}.key} = n; }) { } (
            builtins.attrNames entities
          )
          // {
            ${src "tension" "taut"}.tension = "taut";
            ${src "tension" "slack"}.tension = "slack";
          };
        containment = builtins.mapAttrs (n: e: {
          inherit (e) parent key;
          identity = src "entity" n;
          marked = false;
          bindings = own n;
        }) entities;
        cuts = { };
      }
      (
        overAsking (n: {
          inherit members;
          sources = sourcesOf n;
        })
      );
  projection = genDelivery.project {
    selectNodes = v: v.askers;
    inherit instances;
  } cnfR values;
in
{
  askedForArguments = overAsking (
    n:
    let
      inherit
        (genMerge.evalModuleTree { } (
          [
            {
              options.stitches = genMerge.mkOption { type = t.listOf t.str; };
              options.gauge = genMerge.mkOption { type = t.listOf t.str; };
            }
          ]
          ++ projection.nodes.${n}.classes.couching
        ))
        config
        ;
      gauge = builtins.tryEval (builtins.deepSeq config.gauge config.gauge);
    in
    {
      stitches = builtins.sort builtins.lessThan config.stitches;
      gauge = if gauge.success then gauge.value else "refused";
    }
  );
}
