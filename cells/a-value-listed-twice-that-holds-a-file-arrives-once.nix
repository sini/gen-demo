# A condition on the loom brings the same named thread twice, and the thread holds a file, so it has no
# digest to be compared by. The loom has it once: in what `project` delivers and in its membership graph,
# however the loom lists its sections. LIVE CONTROL: two threads of one name that hold different files are
# two, in both. Red where the membership graph compares the copies by digest alone: it holds the thread
# twice.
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
  # the thread's class content holds a file, which the identity mint refuses
  thread = n: file: {
    name = n;
    nixos = {
      marks = [ n ];
      pattern = [ file ];
    };
  };
  tassel = thread "tassel" ../aspect-cnf.nix;
  onALoom = includes: guard (pred.has "loom") { inherit includes; };
  aspects =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        aspects = {
          warp.includes = [ (thread "selvedge" ../aspect-cnf.nix) ];
          trim = onALoom [
            tassel
            tassel
          ];
          fray = onALoom [
            (thread "tassel" ../aspect-cnf.nix)
            (thread "tassel" ../flake.nix)
          ];
        };
      }
    ]).config.aspects;
  looms = {
    written = [
      "warp"
      "trim"
    ];
    reversed = [
      "trim"
      "warp"
    ];
    frayed = [
      "warp"
      "fray"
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
        [
          {
            options.marks = genMerge.mkOption { type = genMerge.types.listOf genMerge.types.str; };
            # declared so the class content evaluates; only the marks are read
            options.pattern = genMerge.mkOption { type = genMerge.types.listOf genMerge.types.raw; };
          }
        ]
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
  once = [
    "selvedge"
    "tassel"
  ];
  twice = [
    "selvedge"
    "tassel"
    "tassel"
  ];
in
{
  construct = [ "a-value-listed-twice-that-holds-a-file-arrives-once" ];
  check = asserts (
    lib.all (n: delivered n == once && graphed n == once) [
      "written"
      "reversed"
    ]
    && delivered "frayed" == twice
    && graphed "frayed" == twice
  );
}
