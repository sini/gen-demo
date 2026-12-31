{
  asserts,
  genAspects,
  genMerge,
  genDelivery,
  inputs,
  lib,
}:
let
  inherit (genAspects) guard pred;
  cnf = import ../aspect-cnf.nix // {
    nodeKinds = [
      "loom"
      "bobbin"
    ];
  };
  id = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  bobbins = [
    "red"
    "blue"
  ];
  entity = n: {
    identity = id n;
    parent = if n == "frame" then null else "frame";
    key = if n == "frame" then "loom" else "bobbin";
    marked = false;
    bindings = { };
  };
  # The loom's independently listed finish applies to both bobbins.
  aspects =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        aspects = {
          weave.includes = [ "finish" ];
          finish = guard (pred.has "bobbin") { nixos.marks = [ "finish" ]; };
          trim.nixos.marks = [ "trim" ];
          hem.nixos.marks = [ "hem" ];
        };
      }
      { aspects.weave = guard (pred.eq [ "bobbin" ] "red") { includes = genMerge.mkForce [ "trim" ]; }; }
      { aspects.weave = guard (pred.eq [ "bobbin" ] "blue") { includes = [ "hem" ]; }; }
    ]).config.aspects;
  inspect =
    names:
    let
      scopes = lib.genAttrs names (n: {
        members = [ "weave" ];
        sources = {
          loom = id "frame";
        }
        // lib.optionalAttrs (n != "frame") { bobbin = id n; };
      });
      instances = genAspects.instancesFor cnf aspects {
        suppliers = lib.listToAttrs (
          map (n: lib.nameValuePair (id n) { ${(entity n).key} = n; }) ([ "frame" ] ++ bobbins)
        );
        containment = lib.genAttrs ([ "frame" ] ++ bobbins) entity;
        cuts = { };
      } scopes;
      p = genDelivery.project {
        selectNodes = _: builtins.mapAttrs (_: scope: { aspects = scope.members; }) scopes;
        inherit instances;
      } cnf { inherit aspects; };
      read =
        graph:
        let
          item = k: graph.items.${k};
          receiver =
            i:
            if i.formals ? bobbin then
              (lib.findFirst (n: id n == i.formals.bobbin) "unknown" bobbins)
            else
              "frame";
          route =
            k:
            let
              v = item k;
              origin = instances.instantiates.${v.eid} or [ v.eid ];
              who = if instances.vertices ? ${v.eid} then receiver instances.vertices.${v.eid} else "static";
            in
            "${builtins.head origin}/${who}";
        in
        lib.listToAttrs (
          map (
            k: lib.nameValuePair (route k) (builtins.sort builtins.lessThan (map route (item k).successors))
          ) graph.roots
        );
    in
    builtins.mapAttrs (_: read) p.occurrenceGraph;
  together = inspect [
    "frame"
    "red"
  ];
in
{
  construct = [ "a-list-priority-stays-with-its-receiver" ];
  check = asserts (
    together.frame == {
      "weave/frame" = [
        "finish/blue"
        "finish/red"
      ];
      "weave/red" = [ "trim/static" ];
      "weave/blue" = [ "hem/static" ];
    }
    && together.red == { "weave/red" = [ "trim/static" ]; }
    && (inspect [ "frame" ]).frame == together.frame
    && (inspect [ "red" ]).red == together.red
  );
}
