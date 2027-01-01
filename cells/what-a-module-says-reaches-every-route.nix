{
  asserts,
  genAspects,
  genMerge,
  genDelivery,
  inputs,
}:
let
  inherit (genAspects) guard pred;
  # every aspect carries its own name, and lists the selvedge where it says it is taut
  cnf = import ../aspect-cnf.nix // {
    aspectModules = [
      (
        { name, config, ... }:
        {
          nixos.marks = genMerge.mkIf (name == "hem") [ "module" ];
          includes = genMerge.mkIf (name == "hem" && config.description == "taut") [ "selvedge" ];
        }
      )
      # one that says to outweigh everything else that is said of the hem's own pattern
      (
        { name, config, ... }:
        {
          nixos = genMerge.mkIf (name == "hem" && config.description == "starched") (
            genMerge.mkForce { marks = [ "starch" ]; }
          );
        }
      )
    ];
  };
  loom = inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: "loom");
  woven =
    definitions:
    let
      tree =
        (genMerge.evalModuleTree { } (
          [
            { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
            { aspects.selvedge.nixos.marks = [ "selvedge" ]; }
            { aspects.fringe.nixos.marks = [ "fringe" ]; }
          ]
          ++ map (hem: { aspects = { inherit hem; }; }) definitions
        )).config.aspects;
      instances =
        genAspects.instancesFor cnf tree
          {
            suppliers.${loom}.loom = "loom";
            containment = { };
            cuts = { };
          }
          {
            loom = {
              members = [
                "hem"
                "fringe"
              ];
              sources.loom = loom;
            };
          };
      projected = genDelivery.project {
        inherit instances;
        selectNodes = _: {
          loom.aspects = [
            "hem"
            "fringe"
          ];
        };
      } cnf { aspects = tree; };
    in
    builtins.sort builtins.lessThan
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
  hem = {
    description = "taut";
    nixos.marks = [ "hem" ];
  };
  starched = hem // {
    description = "starched";
  };
  stiff = [
    "fringe"
    "starch"
  ];
  atLoom = guard (pred.has "loom");
  elsewhere = guard (pred.eq [ "loom" ] "another loom");
  thread.nixos.marks = [ "thread" ];
  all = [
    "fringe"
    "hem"
    "module"
    "selvedge"
  ];
in
{
  construct = [ "what-a-module-says-reaches-every-route" ];
  check = asserts (
    woven [ hem ] == all
    && woven [ (atLoom hem) ] == all
    &&
      woven [
        thread
        (atLoom hem)
      ] == all ++ [ "thread" ]
    &&
      woven [
        thread
        (elsewhere hem)
      ] == [
        "fringe"
        "module"
        "thread"
      ]
    && woven [ (elsewhere hem) ] == [ "fringe" ]
    # a force ends at the hem: the fringe beside it stays
    && woven [ starched ] == stiff
    && woven [ (atLoom starched) ] == stiff
    &&
      woven [
        thread
        (atLoom starched)
      ] == stiff
  );
}
