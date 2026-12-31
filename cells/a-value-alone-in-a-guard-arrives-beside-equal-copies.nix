# Two sections of a loom each carry an equal selvedge, so the loom has it once. A condition on the loom
# brings one thread more, a named value that nothing else writes. `project` delivers both, as the
# membership graph says, however the loom lists its sections. LIVE CONTROL: the same loom without the
# thread. Red where `project` looks the lone value up under its address: the evaluation aborts.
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
  cnf = import ../aspect-cnf.nix;
  id = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  named = n: {
    name = n;
    nixos.marks = [ n ];
  };
  section = {
    includes = [ (named "selvedge") ];
  };
  aspects =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        aspects = {
          warp = section;
          weft = section;
          # one thread more, where the loom is a loom
          trim = guard (pred.has "loom") { includes = [ (named "tassel") ]; };
        };
      }
    ]).config.aspects;
  looms = {
    written = [
      "warp"
      "weft"
      "trim"
    ];
    reversed = [
      "trim"
      "weft"
      "warp"
    ];
    bare = [
      "warp"
      "weft"
    ];
  };
  projected = genDelivery.project {
    selectNodes = _: builtins.mapAttrs (_: members: { aspects = members; }) looms;
    instances =
      genAspects.instancesFor cnf aspects
        {
          suppliers = lib.listToAttrs (map (n: lib.nameValuePair (id n) { loom = n; }) (lib.attrNames looms));
          containment = { };
          cuts = { };
        }
        (
          builtins.mapAttrs (n: members: {
            inherit members;
            sources.loom = id n;
          }) looms
        );
  } cnf { inherit aspects; };
  marks =
    modules:
    lib.sort lib.lessThan
      (genMerge.evalModuleTree { } (
        [ { options.marks = genMerge.mkOption { type = genMerge.types.listOf genMerge.types.str; }; } ]
        ++ modules
      )).config.marks;
  delivered = n: marks projected.nodes.${n}.classes.nixos;
  graphed =
    n:
    let
      inherit (projected.membershipGraph.${n}) items;
    in
    marks (
      lib.concatMap (k: lib.optional (items.${k}.entry.nixos or null != null) items.${k}.entry.nixos) (
        lib.attrNames items
      )
    );
  both = [
    "selvedge"
    "tassel"
  ];
in
{
  construct = [ "a-value-alone-in-a-guard-arrives-beside-equal-copies" ];
  check = asserts (
    lib.all (n: delivered n == both && graphed n == both) [
      "written"
      "reversed"
    ]
    && delivered "bare" == [ "selvedge" ]
    && graphed "bare" == [ "selvedge" ]
  );
}
