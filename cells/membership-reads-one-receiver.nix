{
  asserts,
  genAspects,
  genMerge,
  genDelivery,
  genRules,
  inputs,
}:
let
  cnf = import ../aspect-cnf.nix // {
    nodeKinds = [ "loom" ];
  };
  source = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  aspects =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        aspects.north.includes = [ "finish" ];
        aspects.finish = genAspects.guard (genAspects.pred.has "loom") { description = "woven"; };
        aspects.south.includes = throw "the south list is broken";
      }
    ]).config.aspects;
  scopes =
    builtins.mapAttrs
      (n: _: {
        members = [ n ];
        sources.loom = source n;
      })
      {
        north = { };
        south = { };
      };
  instances = genAspects.instancesFor cnf aspects {
    suppliers = {
      ${source "north"}.loom = "north";
      ${source "south"}.loom = "south";
    };
    containment = { };
  } scopes;
  p = genDelivery.project {
    inherit instances;
    selectNodes = _: builtins.mapAttrs (_: scope: { aspects = scope.members; }) scopes;
  } cnf { inherit aspects; };
  g = p.occurrenceGraph.north;
  root = g.items.${builtins.head g.roots};
  # South may ask for north's roots even while a nested part in north awaits a supplier.
  openQuestion =
    broken:
    let
      declared = [
        "loom"
        "dye"
      ];
      base = {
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
              inherit declared;
              key = "weave";
              lambdasPath = [ "lambdas" ];
              aspectPaths = [ [ "aspects" ] ];
            }
            {
              aspects.north.includes = [
                "weave"
                "trim"
              ];
              aspects.weave = { loom, ... }: {
                description = loom;
                includes = [ ({ dye, ... }: { description = dye; }) ];
              };
              aspects.trim.description = "trim";
              aspects.south.includes =
                if broken then
                  throw "south"
                else if builtins.length graph.roots == 1 then
                  [ "trim" ]
                else
                  [ ];
            }
          )
        ]).config;
      settings = base // {
        ref = genRules.mkApply {
          cnf = base;
          inherit declared;
          inherit (cfg) lambdas;
        };
      };
      relation = genAspects.instancesFor settings cfg.aspects {
        suppliers = {
          ${source "north"}.loom = "north";
          ${source "south"}.loom = "south";
        };
        containment = { };
      } scopes;
      result = genDelivery.project {
        instances = relation;
        selectNodes = _: builtins.mapAttrs (_: scope: { aspects = scope.members; }) scopes;
      } settings cfg;
      graph = result.occurrenceGraph.north;
      first = graph.items.${builtins.head graph.roots};
    in
    builtins.length graph.roots == 1
    && builtins.length (builtins.attrNames graph.items) == 3
    && builtins.length first.successors == 2
    && (graph.items.${builtins.elemAt first.successors 1}.eid == "trim");
  fails = value: !(builtins.tryEval (builtins.deepSeq value true)).success;
in
{
  construct = [ "membership-reads-one-receiver" ];
  check = asserts (
    map (key: g.items.${key}.entry.description) root.successors == [ "woven" ]
    && fails p.occurrenceGraph.south.roots
    && fails instances.reaches
    && openQuestion true
    && openQuestion false
  );
}
