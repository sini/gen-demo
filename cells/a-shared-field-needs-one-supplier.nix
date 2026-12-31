{
  asserts,
  inputs,
  genAspects,
  genRules,
  genMerge,
  genDelivery,
  lib,
}:
let
  id = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  kinds = [
    "loom"
    "bobbin"
  ];
  base = {
    nodeKinds = kinds;
    moduleArgs = {
      config = true;
      lib = true;
    };
    keySemantics.nixos.category = "class";
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  cfg =
    (genMerge.evalModuleTree { } [
      {
        options.aspects = (genAspects.mkAspectSchema base).mkAspectOption { };
        options.lambdas = genRules.lambdas;
      }
      (genRules.defunctionalize
        {
          cnf = base;
          declared = kinds;
          key = "bobbin";
          aspectPaths = [ [ "aspects" ] ];
          lambdasPath = [ "lambdas" ];
        }
        {
          aspects.pattern = { loom, ... }: {
            label = ctx: { description = ctx.bobbin or "only the loom"; };
          };
          aspects.weave = { loom, ... }: {
            description = loom;
            cold = { loom, ... }: throw "the captured field was opened during delivery";
            inner = { loom, ... }: {
              label = { bobbin, ... }: { description = bobbin; };
            };
            nixos = { bobbin, ... }: { marks = [ "class-${bobbin}" ]; };
            label = { bobbin, ... }: { description = bobbin; };
            includes = [ ({ bobbin, ... }: { nixos.marks = [ bobbin ]; }) ];
          };
        }
      )
    ]).config;
  configuration =
    limits:
    base
    // {
      ref = genRules.mkApply (
        limits
        // {
          cnf = base;
          declared = kinds;
          inherit (cfg) lambdas;
        }
      );
    };
  ask =
    limits: names:
    let
      cnf = configuration limits;
      nodes = lib.genAttrs names (_: {
        aspects = [
          "weave"
          "pattern"
        ];
      });
      entities = {
        frame = "loom";
        red = "bobbin";
        blue = "bobbin";
      };
      instances =
        genAspects.instancesFor cnf cfg.aspects
          {
            containment = lib.mapAttrs (n: key: {
              inherit key;
              parent = if n == "frame" then null else "frame";
              identity = id n;
              marked = false;
              bindings = { };
            }) entities;
            cuts = { };
            suppliers = lib.mapAttrs' (n: key: lib.nameValuePair (id n) { ${key} = n; }) entities;
          }
          (
            lib.genAttrs names (n: {
              members = [
                "weave"
                "pattern"
              ];
              sources = {
                loom = id "frame";
                bobbin = id n;
              };
            })
          );
      projected = genDelivery.project {
        inherit instances;
        selectNodes = _: nodes;
      } cnf cfg;
      at = n: builtins.head instances.reaches.${n}.weave;
    in
    {
      inherit at;
      pattern = instances.vertices.${builtins.head instances.reaches.red.pattern}.entry;
      entry = instances.vertices.${at "red"}.entry;
      marks = lib.mapAttrs (
        _: node:
        (lib.evalModules {
          modules = [
            { options.marks = lib.mkOption { type = lib.types.listOf lib.types.str; }; }
          ]
          ++ node.classes.nixos;
        }).config.marks
      ) projected.nodes;
    };
  both = ask { } [
    "red"
    "blue"
  ];
  narrow = ask { nodeKinds = [ "loom" ]; } [
    "red"
    "blue"
  ];
  one = ask { } [ "red" ];
in
{
  construct = [ "a-shared-field-needs-one-supplier" ];
  check = asserts (
    both.at "red" == both.at "blue"
    && both.at "red" == one.at "red"
    && both.entry.description == "frame"
    && builtins.elem "cold" (builtins.attrNames both.entry)
    && !(builtins.tryEval both.entry.inner.label.description).success
    && one.entry.inner.label.description == "red"
    && one.entry.label.description == "red"
    && !(builtins.tryEval both.pattern.label.description).success
    && builtins.toJSON narrow.pattern == builtins.toJSON { label.description = "only the loom"; }
    && !(builtins.tryEval both.entry.label.description).success
    &&
      lib.mapAttrs (_: lib.sort lib.lessThan) both.marks == {
        red = [
          "class-red"
          "red"
        ];
        blue = [
          "blue"
          "class-blue"
        ];
      }
  );
}
