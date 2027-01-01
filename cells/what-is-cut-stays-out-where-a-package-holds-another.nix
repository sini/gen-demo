# A panel wants no fringe, and lists a bolt that holds another bolt with the same output path, and that one
# lists the fringe. The two bolts are equal to Nix, so the loom has one, and the fringe does not come through
# the other: asked of the graph and built from the content, however the loom lists its pieces, and whether the
# panel cuts the fringe or the loom does at the panel. The same holds where a second panel lists a bolt of that
# path that includes something else. LIVE CONTROL: where the panel's bolt lists the fringe itself, a second panel
# that lists the same bolt and cuts nothing brings it. Red where the second bolt is taken to stand at places nobody wrote: building the loom then
# runs out of memory.
{
  asserts,
  genAspects,
  genMerge,
  genDelivery,
  inputs,
  lib,
}:
let
  # the corpus' own classes, and a key that lists what is cut
  cnf =
    let
      base = import ../aspect-cnf.nix;
    in
    base
    // {
      # a piece that is a package holds the keys of one
      freeformKeys = base.freeformKeys ++ [
        "type"
        "outPath"
      ];
      keySemantics = base.keySemantics // {
        without.category = "cut";
      };
    };
  id = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  piece = n: { nixos.marks = [ n ]; };
  bolt =
    includes:
    piece "bolt"
    // {
      name = "bolt";
      type = "derivation";
      outPath = "/bolt";
      inherit includes;
    };
  # What the loom has where the panel lists the bolt `held` and a second panel lists `beside`, asked and built.
  weave =
    order: cut: held: beside:
    let
      aspects =
        (genMerge.evalModuleTree { } [
          { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
          {
            aspects = {
              panel =
                piece "panel"
                // cut.panel
                // {
                  includes = [ held ];
                };
              valance = piece "valance" // {
                includes = beside;
              };
              fringe = piece "fringe";
              hem = piece "hem";
            };
          }
        ]).config.aspects;
      members = order [
        "panel"
        "valance"
      ];
      projected = genDelivery.project {
        selectNodes = _: { loom.aspects = members; };
        instances =
          genAspects.instancesFor cnf aspects
            {
              suppliers.${id "loom"}.loom = "loom";
              containment = { };
              inherit (cut) cuts;
            }
            {
              loom = {
                inherit members;
                sources.loom = id "loom";
              };
            };
      } cnf { inherit aspects; };
      marks =
        modules:
        lib.sort lib.lessThan
          (genMerge.evalModuleTree { } (
            [ { options.marks = genMerge.mkOption { type = genMerge.types.listOf genMerge.types.str; }; } ]
            ++ modules
          )).config.marks;
      graph = projected.membershipGraph.loom;
      reached = builtins.genericClosure {
        startSet = map (key: { inherit key; }) graph.roots;
        operator = x: map (key: { inherit key; }) (graph.itemAt x.key).successors;
      };
    in
    {
      built = marks projected.nodes.loom.classes.nixos;
      asked = marks (map (x: (graph.itemAt x.key).entry.nixos) reached);
    };
  # the panel says what it cuts, or the loom does, for the panel alone
  ways = [
    {
      panel.without = [ "fringe" ];
      cuts = { };
    }
    {
      panel = { };
      cuts.loom.panel = [ "fringe" ];
    }
  ];
  has =
    pieces: held: beside:
    lib.all
      (
        order:
        lib.all (
          cut:
          weave order cut held beside == {
            built = pieces;
            asked = pieces;
          }
        ) ways
      )
      [
        lib.id
        lib.reverseList
      ];
in
{
  construct = [ "what-is-cut-stays-out-where-a-package-holds-another" ];
  check = asserts (
    has [ "bolt" "panel" "valance" ] (bolt [ (bolt [ "fringe" ]) ]) [ ]
    && has [ "bolt" "panel" "valance" ] (bolt [ "fringe" ]) [ (bolt [ "hem" ]) ]
    && has [ "bolt" "fringe" "panel" "valance" ] (bolt [ "fringe" ]) [ (bolt [ "fringe" ]) ]
  );
}
