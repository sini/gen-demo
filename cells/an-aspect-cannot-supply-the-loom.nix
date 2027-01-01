{
  asserts,
  inputs,
  genAspects,
  genMerge,
}:
let
  cnf = {
    nodeKinds = null;
    keySemantics.nixos.category = "class";
  };
  tree =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        aspects = {
          pattern = genAspects.guard (genAspects.pred.has "loom") { nixos.marks = [ "woven" ]; };
          fringe.nixos.marks = [ "fringe" ];
        };
      }
    ]).config.aspects;
  fringe = genAspects.aspectId [ ] (genAspects.graphFacts cnf tree).nodeData.fringe;
  loom = inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: "loom");
  reaches =
    source:
    (genAspects.instancesFor cnf tree
      {
        suppliers.${source}.loom = "oak";
        containment = { };
        cuts = { };
      }
      {
        cloth = {
          members = [ "pattern" ];
          sources.loom = source;
        };
      }
    ).byNode.cloth.reaches;
in
{
  construct = [ "an-aspect-cannot-supply-the-loom" ];
  check = asserts (
    builtins.length (reaches loom).pattern == 1
    && !(builtins.tryEval (builtins.deepSeq (reaches fringe) true)).success
  );
}
