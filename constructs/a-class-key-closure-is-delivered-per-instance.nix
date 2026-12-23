# ── a class-key closure is delivered per instance. gen-rules' `defunctionalize` lowers a class-key
# closure over `bobbin` (`hem.couching = { bobbin, ... }: …`) to a guard placed at `hem`'s include
# position, and a closure written at an include position to the same. Each is an anonymous
# parametric declaration: gen-aspects publishes it as a node with a site edge from `hem`,
# `instancesFor` mints it per thimble that supplies a bobbin and declines it at the one that does
# not, and gen-delivery `project` delivers it through those instances. `pewter` and `damask` each
# receive their own bobbin's stitches; `faille` receives none. The control `welt` is a class-key
# module function with `bobbin` defaulted beside `config`: it is a module slot, never lifted, so its
# realization refuses the undefined module argument exactly as before.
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
    keySemantics.spool-claims.category = "channel";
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
  deliver =
    members: aspectDecls:
    let
      load = genRules.defunctionalize {
        inherit cnf;
        declared = D;
        key = "gen-demo:a-class-key-closure-is-delivered-per-instance";
        lambdasPath = [ "lambdas" ];
        aspectPaths = [ [ "aspects" ] ];
      };
      values =
        (genMerge.evalModuleTree { } [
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
          (load aspectDecls)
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
          [
            { freeformType = t.lazyAttrsOf t.anything; }
            { config._module.args.pkgs = "loom"; }
          ]
          ++ (projection.nodes.${n}.classes.couching or [ ])
        )).config.stitches or [ ];
    in
    {
      stitches = builtins.listToAttrs (
        map (n: {
          name = n;
          value = stitchesAt n;
        }) thimbles
      );
      sites = (genAspects.graphFacts cnfR values.aspects).includeSitesOf.${builtins.head members};
      aspect = values.aspects.${builtins.head members};
    };
in
{
  classKeyClosure = deliver [ "hem" ] {
    aspects.hem.couching = { bobbin, ... }: { stitches = [ "hem-${bobbin}" ]; };
    aspects.hem.includes = [ ({ bobbin, ... }: { couching.stitches = [ "hem-inline-${bobbin}" ]; }) ];
  };
  # A REQUIRED coordinate absent at the node: `{ bobbin, config, ... }` at a static class key. `faille`
  # supplies no bobbin, so the lift's guard is FALSE there and declined; `seam`'s content is still
  # served. This is den v1's silent drop of a module whose required argument the host lacks.
  requiredAbsent = deliver [ "hem" "seam" ] {
    aspects.hem.couching =
      { bobbin, config, ... }:
      {
        stitches = [ "hem-${bobbin}" ];
      };
    aspects.seam.couching.stitches = [ "seam" ];
  };
  # The same closure in a FIRED body (`w`'s instance): the applied stratum, a separate row. There the
  # guard is left in the instance body, served where TRUE and refused where FALSE.
  requiredAbsentFired = deliver [ "w" "seam" ] {
    aspects.w =
      { ... }:
      {
        couching =
          { bobbin, config, ... }:
          {
            stitches = [ "w-${bobbin}" ];
          };
      };
    aspects.seam.couching.stitches = [ "seam" ];
  };
  # An aspect DEFINED TWICE through `mkMerge`: one definition static content, the other a
  # `{ bobbin, config, pkgs, ... }:` closure at its class key. gen-rules lifts the closure to a guard
  # placed at `mh`'s include position 0, an anonymous parametric node, so every thimble receives `mh`'s
  # content and only those supplying a bobbin receive the closure's.
  mergedClassKeyClosure = deliver [ "mh" ] {
    aspects.mh = genMerge.mkMerge [
      { couching.stitches = [ "mh" ]; }
      {
        couching =
          {
            bobbin,
            config,
            pkgs,
            ...
          }:
          {
            stitches = [ "mh-${bobbin}-${pkgs}" ];
          };
      }
    ];
  };
  # One aspect with THREE definition sites merged: a class-key module function, a class-key closure
  # over `bobbin` beside `config` and `pkgs`, and a coordinate-only function returning a list at a
  # declared CHANNEL key, which rides verbatim and is read by applying it to a thimble's coordinates.
  mergedThreeSites = deliver [ "mh3" ] {
    aspects.mh3 = genMerge.mkMerge [
      {
        couching =
          { config, ... }:
          {
            stitches = [ "mh3-static" ];
          };
      }
      {
        couching =
          {
            bobbin,
            config,
            pkgs,
            ...
          }:
          {
            stitches = [ "mh3-${bobbin}-${pkgs}" ];
          };
      }
      { spool-claims = { bobbin, ... }: [ "claim-${bobbin}" ]; }
    ];
  };
  # BOUNDARY: the same aspect with its first class-key function written with open formals only,
  # `{ ... }:`. gen-rules' lowering refuses it by name (neither a module function of `cnf.moduleArgs`
  # nor a closure over declared coordinates), a separate row from the placed guard.
  mergedThreeSitesOpen = deliver [ "mh3" ] {
    aspects.mh3 = genMerge.mkMerge [
      {
        couching =
          { ... }:
          {
            stitches = [ "mh3-static" ];
          };
      }
      {
        couching =
          {
            bobbin,
            config,
            pkgs,
            ...
          }:
          {
            stitches = [ "mh3-${bobbin}-${pkgs}" ];
          };
      }
      { spool-claims = { bobbin, ... }: [ "claim-${bobbin}" ]; }
    ];
  };
  classKeyClosureSlotControl = deliver [ "welt" ] {
    aspects.welt.couching =
      {
        config,
        bobbin ? null,
        ...
      }:
      {
        stitches = [ "welt-${if bobbin == null then "none" else bobbin}" ];
      };
  };
}
