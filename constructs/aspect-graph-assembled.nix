# ── C16 — the aspect graph itself, assembled through the contribution protocol (ADR-0012,
# ADR-0010 §3). `cnf` is the SAME value `gen.aspectCnf` above takes, bound once and reused:
# the declaration cannot be read back out of the compose result. `genValues.aspects` is the
# nested aspect root the corpus declares.
{
  genAspects,
  genAssemble,
  genScope,
  genSelect,
  genValues,
  scope,
}:
let
  c16Cnf = import ../aspect-cnf.nix;
  c16Facts = genAspects.graphFacts c16Cnf genValues.aspects;

  # CONTAINMENT travels as `parentGraph`, and the edge runs CHILD -> PARENT (gen-scope groups
  # a `P` contribution's edges by `e.from` and reads `e.to` as the parent).
  c16ParentGraph = genScope.graph.overlays (
    map (
      id:
      let
        p = c16Facts.parentOf.${id};
      in
      if p == null then
        genScope.graph.node id
      else
        genScope.graph.edge {
          from = id;
          to = p;
        }
    ) c16Facts.nodes
  );

  # INCLUDES travels under a label of the caller's own. NOT `I` — that is gen-scope's own
  # import relation between scopes, reserved by gen-assemble at the entry.
  c16IncludesGraph = genScope.graph.overlays (
    builtins.concatMap (
      id:
      map (
        t:
        genScope.graph.edge {
          from = id;
          to = t;
        }
      ) c16Facts.includesOf.${id}
    ) c16Facts.nodes
  );

  c16AspectGraph = {
    name = "aspect-graph";
    nodes = c16Facts.nodes; # DECLARED membership; the only key that says a node exists
    parentGraph = c16ParentGraph;
    edgeGraphs = [
      {
        label = "declares";
        graph = c16IncludesGraph;
      }
    ];
    # A STATED PROJECTION of `nodeData`, not the raw record — `eyelet`/`includes` would
    # otherwise enter the assembly twice, once as shape and once as content, and `id_hash` is
    # internal addressing only (ADR-0016 ruling 5), read through the selector context below.
    #
    # ★ TOTAL OVER `nodes`, AND THE HETEROGENEITY IT ABSORBS IS THE LIBRARY'S OWN RULING.
    # gen-aspects' membership predicate admits a GUARD LEAF as a node — `walk.nix`, verbatim:
    # "a nested aspect or a guard leaf is a node, class content is not" — and a guard record
    # carries neither `key` nor `description`, only `{ __guard; fragments; meta; name; }`. So
    # `inherit (v) key description` was total only while this corpus declared no guard at an
    # aspect key; `aspects.stitch.trim` (the multi-definition witness 2) made it abort
    # `attribute 'description' missing`. The walk id is the right name to fall back to and not
    # merely an available one: `facts.nix` rules the node id the origin-qualified WALK POSITION
    # and deliberately NOT `identity.key`, because a guard record's minted key is its
    # predicate-and-body hash rather than its position, so `id` is the only name a guard leaf
    # has here. `description = null` is gen-aspects' own representable absence, the same answer
    # `gusset` gives for a declared-but-unset class.
    decls = builtins.mapAttrs (id: v: {
      key = v.key or id;
      description = v.description or null;
    }) c16Facts.nodeData;
  };

  # THE SECOND CONTRIBUTION — the corpus's own node registry, which already declares aspect
  # membership. The union point is only exercised because something else is in the list.
  c16RegNodes = genValues.thimbles // genValues.bobbins;
  c16Registry = {
    name = "node-registry";
    nodes = builtins.attrNames c16RegNodes;
    edgeGraphs = [
      {
        label = "members";
        graph = genScope.graph.overlays (
          builtins.concatMap (
            id:
            map (
              a:
              genScope.graph.edge {
                from = id;
                to = a;
              }
            ) (genValues.thimbles.${id}.aspects or [ ])
          ) (builtins.attrNames genValues.thimbles)
        );
      }
    ];
  };

  c16Contributions = [
    c16AspectGraph
    c16Registry
  ];
  c16Union = genAssemble.unionContributions { } c16Contributions;
  c16Assembled = genAssemble.assemble { } c16Contributions;

  # ── the queries — §3.3's primitive table, both doors ──
  #
  # `c16Structural` is the same binding oracle 5's instance below substitutes — one call site
  # defined once and reused by both. `c16LabelGraph` reads one label's graph back off the
  # union (post-protocol); `c16Out` turns that graph into the `id -> [ids]` accessor each label
  # needs, by the same from/to convention as containment above.
  c16Structural = genAssemble.structuralDecls c16Assembled.nodes;
  c16LabelGraph =
    label: (builtins.head (builtins.filter (g: g.label == label) c16Union.edgeGraphs)).graph;
  c16Out = g: id: map (e: e.to) (builtins.filter (e: e.from == id) g.edges);

  c16PerLabel = {
    # THE INVERSION IS THE TOOLKIT'S, NOT HAND-ROLLED: `c16Structural.children` is
    # `genAssemble.structuralDecls`'s own `_self: id: filterAttrs (_: n: n.parent == id) nodes`.
    contains = id: builtins.attrNames (c16Structural.children null id);
    declares = c16Out (c16LabelGraph "declares");
    members = c16Out (c16LabelGraph "members");
  };
  c16Letters = builtins.attrNames c16PerLabel;

  # THE ASSEMBLY, EVALUATED AS THE SCOPE gen-scope's resolution calculus walks: each label `l` is
  # the attribute `edges-l`, and every node declares its boundary marks, none (ADR-0026;
  # gen-authored, so stated rather than defaulted).
  c16Scope = genScope.eval { } (
    c16Structural
    // {
      marks = _: _: [ ];
    }
    // builtins.listToAttrs (
      map (l: {
        name = "edges-${l}";
        value = _: c16PerLabel.${l};
      }) c16Letters
    )
  ) c16Assembled;
  # The nodes `expression` reaches from `from`, sorted.
  c16Follow =
    from: expression:
    builtins.sort builtins.lessThan (
      map (a: a.node)
        (genScope.resolve {
          wf = genScope.wellFormed {
            alphabet = c16Letters;
            inherit expression;
          };
          dataFilter = _: true;
        } c16Scope from).answers
    );

  # The same edges as a LABELLED RECORD, ADR-0012's `{ nodes; labeledEdges; }` written as data, for
  # gen-graph's structural algorithms (`forgetLabels`, `roots`, `leaves`, `cycles`).
  c16Lg = {
    nodes = c16Assembled.nodeOrder;
    labeledEdges =
      id:
      builtins.concatMap (
        l:
        map (t: {
          label = l;
          target = t;
        }) (c16PerLabel.${l} id)
      ) c16Letters;
  };

  # The context is built with `parent` = the PUBLISHED `parentOf`, NOT a key split and NOT
  # `_: null` — the fix §3.4 names. `entryFor` is stated explicitly so the identity the
  # context projects is gen-aspects' own `aspectId`. `sel.kind` is left unsupported (its
  # default `null`): gen-aspects mints no kind value for an aspect node, so there is none to
  # pass and none to invent.
  c16Ctx = genSelect.adapters.registry.mkContext {
    nodes = c16Facts.nodes;
    data = id: c16Facts.nodeData.${id};
    parent = id: c16Facts.parentOf.${id};
    entryFor = id: c16Facts.nodeData.${id};
  };

  # ── oracle 5's instance — the structural-helper substitution, armed two ways ──
  #
  # C16's OWN non-flat assembly: the hand-written `children` (C1's own shape, nothing
  # contained) against the toolkit's `structuralDecls`. The node set cannot move (identity is
  # free by construction); `get`/`subtreeOf` DO move, which is the arming.
  c16ArmHand = genScope.eval { } {
    children = _: _: { };
  } c16Assembled;
  c16ArmToolkit = genScope.eval { } c16Structural c16Assembled;

  # C1's OWN flat assembly, read as `ev`/`scope` are already bound above — never rebuilt here.
  # `structuralDecls` over C1's flat `scope.nodes` gives every node `parent == null` already,
  # so `filterAttrs (_: n: n.parent == id) nodes` is `{ }` for every id — the same answer
  # `ev`'s own hand-written `_: _: { }` gives. The node-set identity is the claim; the arming
  # pair above is what makes it non-vacuous.
  c16O5Toolkit = genScope.eval { } (genAssemble.structuralDecls scope.nodes) scope;
in
{
  inherit
    c16Cnf
    c16Facts
    c16ParentGraph
    c16IncludesGraph
    c16AspectGraph
    c16RegNodes
    c16Registry
    c16Contributions
    c16Union
    c16Assembled
    c16Structural
    c16LabelGraph
    c16Out
    c16PerLabel
    c16Letters
    c16Scope
    c16Follow
    c16Lg
    c16Ctx
    c16ArmHand
    c16ArmToolkit
    c16O5Toolkit
    ;
}
