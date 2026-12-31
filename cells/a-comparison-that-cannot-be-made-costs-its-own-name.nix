# Two threads of one name arrive at a loom, and nothing can say whether they are one: each holds a file, so it
# has no digest, and a leaf that cannot be read. `membershipGraph.itemAt` still answers for every other thread
# and for the first of the two, whether one condition brings them or two sections do. LIVE CONTROL: with a leaf
# that can be read the two are one, and the same questions have the same answers. Red where the loom's items are
# one set that needs every comparison before it can name one item: each question aborts.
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
  thread = n: extra: {
    name = n;
    nixos = {
      marks = [ n ];
    }
    // extra;
  };
  # read by name, the file refuses the digest before the leaf is reached
  tassel =
    leaf:
    thread "tassel" {
      pattern = [ ../aspect-cnf.nix ];
      weight = [ (if leaf == "weighed" then 1 else ({ }).weight) ];
    };
  onALoom = includes: guard (pred.has "loom") { inherit includes; };
  projected =
    leaf:
    let
      aspects =
        (genMerge.evalModuleTree { } [
          { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
          {
            aspects = {
              warp.includes = [ (thread "selvedge" { }) ];
              trim = onALoom [
                (tassel leaf)
                (tassel leaf)
                (thread "knot" { })
              ];
              left.includes = [ (tassel leaf) ];
              right.includes = [ (tassel leaf) ];
            };
          }
        ]).config.aspects;
      looms = {
        conditioned = [
          "warp"
          "trim"
        ];
        sections = [
          "warp"
          "left"
          "right"
        ];
      };
    in
    genDelivery.project {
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
    module:
    (genMerge.evalModuleTree { } [
      {
        options =
          lib.genAttrs
            [
              "marks"
              "pattern"
              "weight"
            ]
            (
              _:
              genMerge.mkOption {
                type = genMerge.types.listOf genMerge.types.raw;
                default = [ ];
              }
            );
      }
      module
    ]).config.marks;
  # the thread the `t`-th include of the `s`-th section brings
  asked =
    leaf: loom: s: t:
    let
      g = (projected leaf).membershipGraph.${loom};
      section = g.itemAt (builtins.elemAt g.roots s);
    in
    marks (g.itemAt (builtins.elemAt section.successors t)).entry.nixos;
  answers = leaf: {
    # beside the two: a thread of another section, and one of the condition that brings them
    conditioned = [
      (asked leaf "conditioned" 0 0)
      (asked leaf "conditioned" 1 2)
    ];
    sections = [ (asked leaf "sections" 0 0) ];
    # the first of the two
    first = [
      (asked leaf "conditioned" 1 0)
      (asked leaf "sections" 1 0)
    ];
  };
in
{
  construct = [ "a-comparison-that-cannot-be-made-costs-its-own-name" ];
  check = asserts (
    answers "unweighed" == {
      conditioned = [
        [ "selvedge" ]
        [ "knot" ]
      ];
      sections = [ [ "selvedge" ] ];
      first = [
        [ "tassel" ]
        [ "tassel" ]
      ];
    }
    && answers "weighed" == answers "unweighed"
    # where they can be compared, both conditions say one
    && asked "weighed" "conditioned" 1 1 == [ "tassel" ]
    &&
      lib.length (
        lib.filter (lib.hasInfix "tassel") (
          lib.attrNames (projected "weighed").membershipGraph.sections.items
        )
      ) == 1
  );
}
