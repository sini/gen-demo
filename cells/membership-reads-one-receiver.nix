{
  asserts,
  genAspects,
  genMerge,
  genDelivery,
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
  fails = value: !(builtins.tryEval (builtins.deepSeq value true)).success;
in
{
  construct = [ "membership-reads-one-receiver" ];
  check = asserts (
    map (key: g.items.${key}.entry.description) root.successors == [ "woven" ]
    && fails p.occurrenceGraph.south.roots
    && fails instances.reaches
  );
}
