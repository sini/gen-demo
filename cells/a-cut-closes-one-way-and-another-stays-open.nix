# A framework declares one key as a cut and calls it what it likes: `omit` here. An aspect lists there what is
# not to be visited below it. The question "is the fringe there?" then has no answer for the fringe alone: it
# depends on the way to it, and it is there when one way is free.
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
  base = import ../aspect-cnf.nix;
  cnf = base // {
    keySemantics = base.keySemantics // {
      omit.category = "cut";
    };
  };
  id = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  piece = n: { nixos.marks = [ n ]; };
  aspects =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        aspects = {
          # the banner wants the panel without its fringe
          banner = piece "banner" // {
            omit = [ "fringe" ];
            includes = [ "panel" ];
          };
          runner = piece "runner" // {
            includes = [ "panel" ];
          };
          panel = piece "panel" // {
            includes = [
              "hem"
              "fringe"
            ];
          };
          hem = piece "hem";
          fringe = piece "fringe";
          # nobody has chosen the pattern, so whether it applies is not decided
          pattern = guard (pred.has "pattern") (piece "pattern");
          plain = piece "plain" // {
            omit = [ "pattern" ];
            includes = [
              "pattern"
              "hem"
            ];
          };
        };
      }
    ]).config.aspects;
  looms = {
    banners = [ "banner" ];
    runners = [ "runner" ];
    both = [
      "banner"
      "runner"
    ];
    # this loom has no hemmer: it omits the hem for itself, whatever it weaves
    unhemmed = [ "runner" ];
    plains = [ "plain" ];
  };
  names = builtins.attrNames looms;
  instances =
    genAspects.instancesFor cnf aspects
      {
        suppliers = lib.listToAttrs (map (n: lib.nameValuePair (id n) { loom = n; }) names);
        containment = { };
        cuts.unhemmed = [ "hem" ];
      }
      (
        builtins.mapAttrs (n: members: {
          inherit members;
          sources.loom = id n;
        }) looms
      );
  project =
    relation:
    genDelivery.project (
      {
        selectNodes = _: builtins.mapAttrs (_: members: { aspects = members; }) looms;
      }
      // relation
    ) cnf { inherit aspects; };
  projected = project { inherit instances; };
  # what a loom has: its class content, evaluated together
  has =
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
  graph = projected.membershipGraph;
  # what one loom's banner leads to, by the edges of its graph
  below =
    n: name:
    let
      inherit (graph.${n}) items;
      follow = k: [ items.${k}.eid ] ++ lib.concatMap follow items.${k}.successors;
      start = lib.findFirst (k: items.${k}.eid == name) null graph.${n}.roots;
    in
    lib.unique (follow start);
in
{
  construct = [ "a-cut-closes-one-way-and-another-stays-open" ];
  check = asserts (
    has "banners" == [
      "banner"
      "hem"
      "panel"
    ]
    &&
      has "runners" == [
        "fringe"
        "hem"
        "panel"
        "runner"
      ]
    # the runner brings the fringe, and the banner takes nothing from the runner
    &&
      has "both" == [
        "banner"
        "fringe"
        "hem"
        "panel"
        "runner"
      ]
    # the edges are those of all ways together: read from the banner they lead on to the fringe, which says
    # nothing about what the banner brought
    &&
      below "both" "banner" == [
        "banner"
        "panel"
        "hem"
        "fringe"
      ]
    &&
      below "banners" "banner" == [
        "banner"
        "panel"
        "hem"
      ]
    # a loom's own cut acts at that loom alone
    &&
      has "unhemmed" == [
        "fringe"
        "panel"
        "runner"
      ]
    # the undecided pattern is cut, so nothing here waits for it
    &&
      has "plains" == [
        "hem"
        "plain"
      ]
    && graph.plains.undecided.behind == { }
    # the relation says what was stopped, and where
    && instances.cut.banners.decided == { panel = [ "fringe" ]; }
    && instances.cut.both.decided == { }
    && instances.cut.unhemmed.decided == { panel = [ "hem" ]; }
    # without the relation nobody could say what was cut, and the banner is refused rather than given a fringe
    && !(builtins.tryEval (builtins.deepSeq (project { }).nodes.banners.classes.nixos true)).success
  );
}
