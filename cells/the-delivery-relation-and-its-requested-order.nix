# `the-delivery-relation-and-its-requested-order` — den-hoag-zln6g stage 1. `project` publishes the
# graph each node's order walks (`occurrenceGraph.<node>`: roots, successors and each item's element,
# contributing occurrence and content), and `order` selects one of two disciplines over it.
#
#   R1 the declared order: `warp` reaches `selvage` and `bobbin`, `selvage -> pick -> nap` and
#      `bobbin -> nap`; it delivers selvage bobbin pick nap, `nap` once.
#   R2 the requested order (`order = "preorder"`): first occurrence, depth first, selvage pick nap
#      bobbin, the payload and element lists aligned.
#   R3 the record is that graph: its roots and successors, read by element, are the authored
#      includes, and a walk of it in the requested order is R2's list.
#   R4 an applied body's inline position is an item: `weft`'s `heddle` instance reaches its body's
#      content, whose element is its own, whose contributing occurrence is the instance, and whose
#      content is read from the record, never through the registry.
#   R5 any other `order` is refused by name, catchably.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
  inputs,
}:
let
  cnf = import ../aspect-cnf.nix // {
    nodeKinds.loom = true;
  };
  inherit (genAspects) guard pred;
  aspects =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        aspects = {
          selvage.nixos.marks = [ "selvage" ];
          selvage.includes = [ "pick" ];
          pick.nixos.marks = [ "pick" ];
          pick.includes = [ "nap" ];
          nap.nixos.marks = [ "nap" ];
          bobbin.nixos.marks = [ "bobbin" ];
          bobbin.includes = [ "nap" ];
          heddle = guard (pred.has "loom") {
            description = "heddle";
            includes = [ { nixos.marks = [ "reed" ]; } ];
          };
        };
      }
    ]).config.aspects;
  entity = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  r =
    genAspects.instancesFor cnf aspects
      {
        suppliers.${entity "weft"}.loom = "jacquard";
        containment = { };
        cuts = { };
      }
      {
        weft = {
          members = [ "heddle" ];
          sources.loom = entity "weft";
        };
      };
  projectWith =
    opts:
    genDelivery.project
      (
        {
          selectNodes = v: v.hosts;
          instances = r;
        }
        // opts
      )
      cnf
      {
        inherit aspects;
        hosts = {
          warp.aspects = [
            "selvage"
            "bobbin"
          ];
          weft.aspects = [ "heddle" ];
        };
      };
  marksOfModule =
    m:
    builtins.head
      (genMerge.evalModuleTree { } [
        { freeformType = genMerge.types.lazyAttrsOf genMerge.types.anything; }
        m
      ]).config.marks;
  declared = projectWith { };
  requested = projectWith { order = "preorder"; };
  sequence = p: map marksOfModule p.nodes.warp.classes.nixos;
  aligned =
    p: p.nodes.warp.elementIds.nixos == sequence p && p.occurrenceIds.warp.nixos == sequence p;
  r1 =
    sequence declared == [
      "selvage"
      "bobbin"
      "pick"
      "nap"
    ]
    && aligned declared;
  r2 =
    sequence requested == [
      "selvage"
      "pick"
      "nap"
      "bobbin"
    ]
    && aligned requested;
  # A walk of the record: first occurrence, depth first, one visited set across the roots.
  walk =
    g:
    let
      go =
        acc: ks:
        builtins.foldl' (
          a: k:
          if a.seen ? ${k} then
            a
          else
            go {
              seen = a.seen // {
                ${k} = true;
              };
              out = a.out ++ [ k ];
            } g.items.${k}.successors
        ) acc ks;
    in
    (go {
      seen = { };
      out = [ ];
    } g.roots).out;
  r3 =
    let
      g = declared.occurrenceGraph.warp;
      eid = k: g.items.${k}.eid;
    in
    map eid g.roots == [
      "selvage"
      "bobbin"
    ]
    &&
      builtins.mapAttrs (_: it: map eid it.successors) (
        builtins.listToAttrs (
          map (k: {
            name = eid k;
            value = g.items.${k};
          }) (builtins.attrNames g.items)
        )
      ) == {
        selvage = [ "pick" ];
        bobbin = [ "nap" ];
        pick = [ "nap" ];
        nap = [ ];
      }
    && map eid (walk g) == sequence requested;
  r4 =
    let
      g = declared.occurrenceGraph.weft;
      iid = builtins.head r.reaches.weft.heddle;
      inst = builtins.head g.roots;
      body = map (k: g.items.${k}) g.items.${inst}.successors;
      b = builtins.head body;
    in
    g.items.${inst}.eid == iid
    && builtins.length body == 1
    && b.eid != iid
    && b.oid == iid
    && b.entry.nixos.marks == [ "reed" ]
    && !(declared.aspects ? ${b.eid});
  r5 =
    !(builtins.tryEval (builtins.deepSeq (projectWith { order = "postorder"; }).aspects null)).success;
in
{
  construct = [ "the-delivery-relation-and-its-requested-order" ];
  inherit
    r1
    r2
    r3
    r4
    r5
    ;
  check = asserts (r1 && r2 && r3 && r4 && r5);
}
