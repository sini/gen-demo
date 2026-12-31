# ── a class-key function is classified by the coordinates it reads. gen-rules' `defunctionalize`
# reads a function at a class key by its pattern: a required formal outside `cnf.moduleArgs`, or a
# defaulted one the declared set names, is a coordinate, and a function reading one is a closure it
# lifts; a function reading none is a class module, its arguments the class module system's.
# `hem.couching = args@{ ... }: …` and `selvage.couching = _: …` read none: each is a class module,
# delivered to every thimble, and the open one is never handed a bobbin. `w`'s fired body writes
# `couching = { bobbin ? null, ... }: …`: `bobbin` is declared, so it is a closure with condition
# `always`, delivered with the thimble's own bobbin, or its default at `faille`, which supplies none.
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
  cnf = {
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
  # each declaration is loaded as its own module, so several can write one aspect's class key
  deliver =
    members: decls:
    let
      load =
        i:
        genRules.defunctionalize {
          inherit cnf;
          declared = D;
          key = "gen-demo:a-class-key-function-is-classified-by-the-coordinates-it-reads:${toString i}";
          lambdasPath = [ "lambdas" ];
          aspectPaths = [ [ "aspects" ] ];
        };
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
          ++ builtins.genList (i: load i (builtins.elemAt decls i)) (builtins.length decls)
        )).config;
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
            cuts = { };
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
          [
            { freeformType = t.lazyAttrsOf t.anything; }
            { config._module.args.pkgs = "loom"; }
          ]
          ++ (projection.nodes.${n}.classes.couching or [ ])
        )).config.stitches or [ ];
    in
    builtins.listToAttrs (
      map (n: {
        name = n;
        value = stitchesAt n;
      }) thimbles
    );
in
{
  # an open class module: module arguments only, never the thimble's bobbin
  classKeyOpen =
    deliver
      [ "hem" ]
      [
        {
          aspects.hem.couching =
            args@{ ... }:
            {
              stitches = [ (if args ? bobbin then "hem-bobbin" else "hem") ];
            };
        }
      ];
  # `_:`, a class module
  classKeyBareArg =
    deliver
      [ "selvage" ]
      [
        {
          aspects.selvage.couching = _: { stitches = [ "selvage" ]; };
        }
      ];
  # a defaulted declared coordinate in a fired body: a closure, its condition `always`
  classKeyDefaulted =
    deliver
      [ "w" ]
      [
        {
          aspects.w =
            { thimble, ... }:
            {
              couching =
                {
                  bobbin ? null,
                  ...
                }:
                {
                  stitches = [ "w-${if bobbin == null then "none" else bobbin}" ];
                };
            };
        }
      ];

  # The real shape: one aspect's class key written twice, by two declarations. An open
  # `{ ... }:` class module merges with a `{ config, pkgs, ... }:` one; neither reads a coordinate,
  # so both are class modules, delivered together at every thimble.
  classKeyOpenBesideModule =
    deliver
      [ "zen" ]
      [
        { aspects.zen.couching = { ... }: { stitches = [ "zen-open" ]; }; }
        {
          aspects.zen.couching =
            { config, pkgs, ... }:
            {
              stitches = [ "zen-${pkgs}" ];
            };
        }
      ];

  # forward (needs den-hoag-42j86's placed guard): the open module beside a closure over thimble
  classKeyOpenBesideClosure =
    deliver
      [ "zen" ]
      [
        { aspects.zen.couching = { ... }: { stitches = [ "zen-open" ]; }; }
        {
          aspects.zen.couching =
            {
              thimble,
              config,
              pkgs,
              ...
            }:
            {
              stitches = [ "zen-${thimble}-${pkgs}" ];
            };
        }
      ];
}
