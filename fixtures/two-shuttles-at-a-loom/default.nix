# One loom with two shuttles, bone and horn, read twice: `asked`, what its graph leads to from its roots, and `built`,
# what is woven. `tags` are two guards, for bone "bone" and for horn "horn": a tag that is missing shows whose it is.
{
  genAspects,
  genDelivery,
  genMerge,
  inputs,
  lib,
}:
let
  id = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  # the corpus' own classes, and a key that lists what is cut
  cnf =
    let
      base = import ../../aspect-cnf.nix;
    in
    base
    // {
      # a piece that is a package holds the keys of one
      freeformKeys = base.freeformKeys ++ [
        "type"
        "outPath"
      ];
      keySemantics = base.keySemantics // {
        omit.category = "cut";
      };
    };
  entity = parent: key: n: {
    inherit parent key;
    identity = id n;
    marked = false;
    bindings = { };
  };
  marks =
    modules:
    lib.sort lib.lessThan
      (genMerge.evalModuleTree { } (
        [ { options.marks = genMerge.mkOption { type = genMerge.types.listOf genMerge.types.str; }; } ]
        ++ modules
      )).config.marks;
  weave =
    members: pieces:
    let
      aspects =
        (genMerge.evalModuleTree { } [
          { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
          {
            aspects = {
              boneTag = forShuttle "bone" (piece "bone");
              hornTag = forShuttle "horn" (piece "horn");
            }
            // pieces;
          }
        ]).config.aspects;
      projected = genDelivery.project {
        selectNodes = _: { loom.aspects = members; };
        instances =
          genAspects.instancesFor cnf aspects
            {
              suppliers = {
                ${id "loom"}.loom = "loom";
                ${id "bone"}.shuttle = "bone";
                ${id "horn"}.shuttle = "horn";
              };
              containment = {
                loom = entity null "loom" "loom";
                bone = entity "loom" "shuttle" "bone";
                horn = entity "loom" "shuttle" "horn";
              };
              cuts = { };
            }
            {
              loom = {
                inherit members;
                sources.loom = id "loom";
              };
            };
      } cnf { inherit aspects; };
      graph = projected.membershipGraph.loom;
      reached = builtins.genericClosure {
        startSet = map (key: { inherit key; }) graph.roots;
        operator = x: map (key: { inherit key; }) (graph.itemAt x.key).successors;
      };
    in
    {
      built = marks projected.nodes.loom.classes.nixos;
      asked = marks (
        lib.filter (v: v != null) (map (x: (graph.itemAt x.key).entry.nixos or null) reached)
      );
    };
  piece = n: { nixos.marks = [ n ]; };
  named =
    n: includes:
    piece n
    // {
      name = n;
      inherit includes;
    };
  forShuttle = name: genAspects.guard (genAspects.pred.eq [ "shuttle" ] name);
in
{
  inherit piece weave;
  tags = [
    "boneTag"
    "hornTag"
  ];
  spool = named "spool";
  basket = named "basket";
  bolt =
    includes:
    named "bolt" includes
    // {
      type = "derivation";
      outPath = "/bolt";
    };
  behindAShuttle = includes: genAspects.guard (genAspects.pred.has "shuttle") { inherit includes; };
  # `shared` in a panel, `own` from each shuttle and `boneOnly` from bone alone, in the order `order`
  brought =
    {
      shared ? [ ],
      own ? [ ],
      boneOnly ? [ ],
    }:
    order:
    weave
      (order [
        "panel"
        "pattern"
        "ribbon"
      ])
      {
        panel.includes = order shared;
        pattern = genAspects.guard (genAspects.pred.has "shuttle") { includes = order own; };
        ribbon = forShuttle "bone" { includes = order boneOnly; };
      };
  # The loom has these pieces, asked and built, in both orders.
  has =
    pieces: program:
    lib.all
      (
        order:
        program order == {
          built = pieces;
          asked = pieces;
        }
      )
      [
        lib.id
        lib.reverseList
      ];
}
