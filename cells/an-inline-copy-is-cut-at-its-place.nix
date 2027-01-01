{
  asserts,
  genAspects,
  genMerge,
  genDelivery,
  inputs,
}:
let
  cnf = import ../aspect-cnf.nix;
  panel = {
    includes = [ "fringe" ];
  };
  tree =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        aspects = {
          runner.includes = [
            panel
            panel
          ];
          fringe.nixos.marks = [ "fringe" ];
        };
      }
    ]).config.aspects;
  inline = builtins.head (genAspects.graphFacts cnf tree).includesOf.runner;
  loom = inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: "loom");
  read =
    cut:
    genAspects.instancesFor cnf tree
      {
        suppliers.${loom}.loom = "loom";
        containment = { };
        cuts.loom = cut;
      }
      {
        loom = {
          members = [ "runner" ];
          sources.loom = loom;
        };
      };
  one = read { "runner/includes/0" = [ "fringe" ]; };
  both = read [ "fringe" ];
  woven =
    instances:
    let
      projected = genDelivery.project {
        inherit instances;
        selectNodes = _: { loom.aspects = [ "runner" ]; };
      } cnf { aspects = tree; };
    in
    (genMerge.evalModuleTree { } (
      [
        {
          options.marks = genMerge.mkOption {
            type = genMerge.types.listOf genMerge.types.str;
            default = [ ];
          };
        }
      ]
      ++ (projected.nodes.loom.classes.nixos or [ ])
    )).config.marks;
in
{
  construct = [ "an-inline-copy-is-cut-at-its-place" ];
  check = asserts (
    !(builtins.tryEval (builtins.deepSeq (read [ inline ]).cut.loom.decided true)).success
    && one.cut.loom.decided == { "runner/includes/0" = [ "fringe" ]; }
    && woven one == [ "fringe" ]
    && woven both == [ ]
  );
}
