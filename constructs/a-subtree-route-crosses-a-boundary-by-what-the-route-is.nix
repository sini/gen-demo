# ── a-subtree-route-crosses-a-boundary-by-what-the-route-is (ADR-0026; gen-delivery `forward`, den-hoag-esbvg C2) ──
# Deliberately OUTSIDE `config.gen.composed`, the way C74 is: invented names over the REAL
# `genAspects.instancesFor`, `genDelivery.project`, `forward` and `realize`, `project → forward → realize`.
#
# A subtree route `from = { class; subtree = <node>; select; }` gathers the `swatch` cells of every node
# the entity-boundary rule reaches from its root into the target's `bale` cell. The rule is DERIVED from
# the one-step containment the relation carries (gen-aspects publishes it with `innermost`), never from a
# class or node name: every entity is a boundary, a `marked` one is isolated, and a route is OPEN (walks
# `across`) iff neither its root nor its target binds an entity, by identity; any other subtree route
# walks `within`. A node is gathered iff it is the root or EVERY one of its innermost entities is reached.
#
# Containment: bolt ⊃ thread ⊃ fibre; bobbin; selvage (marked) ⊃ tuft. Projection nodes, disjoint from the
# identifiers except `bobbin` (spelled as its entity's identifier), each holding one swatch item, its name:
#   loom none · nBolt bolt · nThread bolt, thread · nFibre bolt, thread, fibre · bobbin bobbin ·
#   nTuft selvage, tuft · nMix bolt, thread, selvage
# A node the relation was handed no scope for (nStray, binding bolt) has unknown entities, so a subtree route
# rooted at it or into it is refused by name. A gather stands at its own declared order: each gathered cell's
# position is read after `order`, so it ties no other order and no other route interleaves it.
{
  genAspects,
  genDelivery,
  genMerge,
  inputs,
  lib,
}:
let
  hashIdentity = inputs.gen.lib.substrate.identity.hashIdentity;
  ent = x: hashIdentity "entity" [ "name" ] (_: "subtree-${x}");
  rec0 = parent: key: x: {
    inherit parent key;
    identity = ent x;
    marked = false;
    bindings = { };
  };
  containment = {
    bolt = rec0 null "warp" "bolt";
    thread = rec0 "bolt" "yarn" "thread";
    fibre = rec0 "thread" "ply" "fibre";
    bobbin = rec0 null "spindle" "bobbin";
    selvage = rec0 null "edge" "selvage" // {
      marked = true;
    };
    tuft = rec0 "selvage" "nap" "tuft";
  };
  suppliers = lib.mapAttrs' (x: e: lib.nameValuePair (ent x) { ${e.key} = "v-${x}"; }) containment;
  sources = {
    loom = { };
    nBolt.warp = ent "bolt";
    nThread = {
      warp = ent "bolt";
      yarn = ent "thread";
    };
    nFibre = {
      warp = ent "bolt";
      yarn = ent "thread";
      ply = ent "fibre";
    };
    bobbin.spindle = ent "bobbin";
    nTuft = {
      edge = ent "selvage";
      nap = ent "tuft";
    };
    nMix = {
      warp = ent "bolt";
      yarn = ent "thread";
      edge = ent "selvage";
    };
  };
  strays.nStray.warp = ent "bolt";
  cnf.keySemantics.swatch.category = "class";
  values =
    (genMerge.evalModuleTree { } [
      ((genAspects.mkAspectSchema cnf).mkAspectModule { })
      {
        aspects = lib.mapAttrs' (n: _: lib.nameValuePair "s-${n}" { swatch.items = [ n ]; }) (
          sources // strays
        );
      }
    ]).config;
  relation =
    genAspects.instancesFor cnf values.aspects
      {
        inherit suppliers containment;
        cuts = { };
      }
      (
        builtins.mapAttrs (n: src: {
          members = [ "s-${n}" ];
          sources = src;
        }) sources
      );
  projectOver =
    nodes: o:
    genDelivery.project ({ selectNodes = vs: vs.nodes; } // o) cnf (
      values // { nodes = builtins.mapAttrs (n: _: { aspects = [ "s-${n}" ]; }) nodes; }
    );
  projectWith = projectOver sources;
  projected = projectWith { instances = relation; };
  # nStray is a projection node; the relation was handed no scope for it
  strayProjected = projectOver (sources // strays) { instances = relation; };
  terminals = {
    swatch = _: null;
    bale =
      { modules, ... }:
      (lib.evalModules {
        modules = [
          {
            options.items = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
            };
          }
        ]
        ++ modules;
      }).config.items;
  };
  subtreeFrom = root: {
    class = "swatch";
    subtree = root;
    select = "declared";
  };
  gather = from: {
    name = "gather";
    producer = "loom";
    site = "gen-demo:subtree";
    order = [ 0 ];
    inherit from;
    recipe.importsAt = [ ];
  };
  forwardOf =
    {
      target,
      from,
      p ? projected,
    }:
    genDelivery.forward { routes.bale.${target} = [ (gather from) ]; } terminals p;
  # the open gather at loom (order [0]) beside a one-node route from nTuft (never gathered) at `order`
  beside =
    order:
    let
      f = genDelivery.forward {
        routes.bale.loom = [
          (gather (subtreeFrom "loom"))
          {
            name = "one";
            producer = "p2";
            site = "gen-demo:subtree";
            inherit order;
            from = {
              class = "swatch";
              node = "nTuft";
              select = "declared";
            };
            recipe.importsAt = [ ];
          }
        ];
      } terminals projected;
      v = (genDelivery.realize { } terminals f.projected).bale.loom;
    in
    builtins.tryEval (builtins.deepSeq v v);
  realizedOf =
    args: (genDelivery.realize { } terminals (forwardOf args).projected).bale.${args.target};
  run =
    root: target:
    let
      f = forwardOf {
        inherit target;
        from = subtreeFrom root;
      };
    in
    {
      inherit (f) openRoutes check;
      # the gathered nodes' items, realized; the list merge realizes a forwarded group last-first
      delivered = realizedOf {
        inherit target;
        from = subtreeFrom root;
      };
      withheld = map (
        w: "${w.node}:${w.label}:${lib.concatStringsSep "+" w.marks}"
      ) f.diagnostics.withheld;
    };
  refuses = v: !(builtins.tryEval (builtins.deepSeq v v)).success;
in
{
  subtreeAdmission = {
    inherit relation projected run;
    g1 = run "loom" "loom";
    g2 = run "nBolt" "nBolt";
    g2b = run "loom" "nBolt";
    g4 = run "nBolt" "loom";
    g7 = run "loom" "nThread";
    # P3: `project` handed no relation carries `containment = null`, and a subtree route over it refuses
    g5 = refuses (realizedOf {
      target = "nThread";
      from = subtreeFrom "loom";
      p = projectWith { };
    });
    g5p = {
      both = refuses (realizedOf {
        target = "loom";
        from = subtreeFrom "loom" // {
          node = "loom";
        };
      });
      neither = refuses (realizedOf {
        target = "loom";
        from = removeAttrs (subtreeFrom "loom") [ "subtree" ];
      });
      notANode = refuses (realizedOf {
        target = "loom";
        from = subtreeFrom "thread";
      });
      # a node the relation was handed no scope for, as target and as root
      scopelessTarget = refuses (realizedOf {
        target = "nStray";
        from = subtreeFrom "loom";
        p = strayProjected;
      });
      scopelessRoot = refuses (realizedOf {
        target = "loom";
        from = subtreeFrom "nStray";
        p = strayProjected;
      });
    };
    # the gather at [0] beside a route at [1] (control), [0,1] and [0,0,5]
    order = {
      at1 = beside [ 1 ];
      at01 = beside [
        0
        1
      ];
      at005 = beside [
        0
        0
        5
      ];
    };
    # one hand-off: `forward` takes no containment of its own
    g6 = refuses (
      genDelivery.forward {
        routes = { };
        containment = { };
      } terminals projected
    );
  };
}
