# Two looms weave the same panel, and one of them wants it without its fringe. The panel is written once and
# says nothing about it: the loom names the place, `cuts.chapel.panel = [ "fringe" ]`. A cut of the whole loom
# would take the fringe the chapel lists for itself as well.
{
  asserts,
  genAspects,
  genMerge,
  genDelivery,
  inputs,
  lib,
}:
let
  cnf = import ../aspect-cnf.nix;
  id = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  piece = n: { nixos.marks = [ n ]; };
  aspects =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        aspects = {
          panel = piece "panel" // {
            includes = [
              "hem"
              "fringe"
              # content written in place: the third entry of the list
              { includes = [ "tassel" ]; }
            ];
          };
          hem = piece "hem";
          fringe = piece "fringe";
          tassel = piece "tassel";
        };
      }
    ]).config.aspects;
  # What each loom has under `cuts`, asked of its graph and built from its content.
  weave =
    looms: cuts:
    let
      projected = genDelivery.project {
        selectNodes = _: builtins.mapAttrs (_: members: { aspects = members; }) looms;
        instances =
          genAspects.instancesFor cnf aspects
            {
              suppliers = lib.mapAttrs' (n: _: lib.nameValuePair (id n) { loom = n; }) looms;
              containment = { };
              inherit cuts;
            }
            (
              builtins.mapAttrs (n: members: {
                inherit members;
                sources.loom = id n;
              }) looms
            );
      } cnf { inherit aspects; };
      built =
        n:
        lib.sort lib.lessThan
          (genMerge.evalModuleTree { } (
            [
              {
                options.marks = genMerge.mkOption {
                  type = genMerge.types.listOf genMerge.types.str;
                };
              }
            ]
            ++ projected.nodes.${n}.classes.nixos
          )).config.marks;
      # content written in place is an item too, under an id and no name
      asked =
        n:
        lib.sort lib.lessThan (
          lib.filter (e: aspects ? ${e}) (
            map (i: i.eid) (lib.attrValues projected.membershipGraph.${n}.items)
          )
        );
    in
    builtins.mapAttrs (n: _: {
      built = built n;
      asked = asked n;
    }) looms;
  both = pieces: {
    built = pieces;
    asked = pieces;
  };
  whole = both [
    "fringe"
    "hem"
    "panel"
    "tassel"
  ];
  shared = {
    market = [ "panel" ];
    chapel = [ "panel" ];
  };
  refused =
    cuts: !(builtins.tryEval (builtins.deepSeq (weave shared cuts).chapel.asked true)).success;
in
{
  construct = [ "one-loom-cuts-inside-a-panel-that-another-shares" ];
  check = asserts (
    weave shared { } == {
      market = whole;
      chapel = whole;
    }
    &&
      weave shared { chapel.panel = [ "fringe" ]; } == {
        market = whole;
        chapel = both [
          "hem"
          "panel"
          "tassel"
        ];
      }
    # the fringe the chapel lists for itself comes another way, and stays
    &&
      (weave (
        shared
        // {
          chapel = [
            "panel"
            "fringe"
          ];
        }
      ) { chapel.panel = [ "fringe" ]; }).chapel == whole
    # which a cut of the whole loom does not leave
    &&
      (weave (
        shared
        // {
          chapel = [
            "panel"
            "fringe"
          ];
        }
      ) { chapel = [ "fringe" ]; }).chapel == both [
        "hem"
        "panel"
        "tassel"
      ]
    # below content written in place, by its position in the list
    &&
      (weave shared { chapel."panel/includes/2" = [ "tassel" ]; }).chapel == both [
        "fringe"
        "hem"
        "panel"
      ]
    # a place that names nothing is refused, not ignored
    && refused { chapel.pannel = [ "fringe" ]; }
    && refused { chapel."panel/includes/0" = [ "fringe" ]; }
  );
}
