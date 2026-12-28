# `aspect-contribution` — C16. The corpus's own aspect facts (`genAspects.graphFacts`) contributed
# through `genAssemble`'s protocol alongside the node registry's declared membership; the assembly
# evaluated as a scope and walked by gen-scope's `resolve`, its labelled record read by gen-graph's
# structural algorithms, and the selector context
# `genSelect.adapters.registry.mkContext` builds over the PUBLISHED parent, both walked; oracle 5's
# structural-helper substitution armed at C16's own non-flat assembly (`children`/`subtreeOf`
# diverge) and at C1's flat one (the node set does not).
#
# C16 — the aspect graph, assembled through the contribution protocol (ADR-0012,
# ADR-0010 §3 toolkit item). The corpus's own aspect facts, contributed alongside the
# node registry's declared membership, queried through gen-scope's resolution calculus and
# gen-select's context; oracle 5's structural-helper substitution armed at C16's own
# non-flat assembly (children/subtreeOf diverge) and at C1's flat one (the node set
# does not).
{
  asserts,
  c16ArmHand,
  c16ArmToolkit,
  c16Assembled,
  c16Ctx,
  c16Facts,
  c16Follow,
  c16Lg,
  c16O5Toolkit,
  c16Union,
  ev,
  genGraph,
  genScope,
  genSelect,
  genValues,
}:
let
  # den-hoag-8hlo3: `interfacing`'s function definition (`gen-modules/interfacing.nix`) is inline content,
  # so it is a node of its own, `interfacing/includes/<address>`, its parent `interfacing`. Its address
  # starts with its path module's anchor, the corpus source's store path, so it is read by structure:
  # one such node, its anchor naming the module file, then the option path.
  anon = builtins.filter (n: builtins.match "interfacing/includes/.*" n != null) c16Facts.nodes;
  anonAddress = builtins.fromJSON (
    builtins.head (builtins.match "interfacing/includes/(.*)" (builtins.head anon))
  );
  anonIsDeclared =
    builtins.length anon == 1
    && c16Facts.parentOf.${builtins.head anon} == "interfacing"
    && builtins.match "k.*%2Fgen-modules%2Finterfacing.nix" (builtins.head anonAddress) != null
    &&
      builtins.tail anonAddress == [
        "aspects"
        "interfacing"
        "includes"
        0
      ];
  # The guard `bartack.includes` places at position 1 is an anonymous parametric declaration, so a node
  # of its own, `bartack/includes/<address>`, its parent `bartack`, read by structure as `anon` is.
  placed = builtins.filter (n: builtins.match "bartack/includes/.*" n != null) c16Facts.nodes;
  placedAddress = builtins.fromJSON (
    builtins.head (builtins.match "bartack/includes/(.*)" (builtins.head placed))
  );
  placedIsDeclared =
    builtins.length placed == 1
    && c16Facts.parentOf.${builtins.head placed} == "bartack"
    && builtins.match "k.*%2Fgen-modules%2Fcorpus.nix" (builtins.head placedAddress) != null
    &&
      builtins.tail placedAddress == [
        "aspects"
        "bartack"
        "includes"
        1
      ];
in
{
  construct = [ "aspect-graph-assembled" ];
  check = asserts (
    # O1/O2 — the facts are a GRAPH, and they assemble; containment survives.
    #
    # ★ `stitch/trim` IS A NODE, AND ITS PRESENCE IS den-hoag-sezf's WITNESS 2 READ
    # STRUCTURALLY. `aspects.stitch.trim` is a guard record, and gen-aspects' walk
    # admits a guard leaf as a node. Pre-fix the two cross-module definitions merged
    # to a raw `{ _type = "merge"; contents = …; }` marker, which carries no
    # `__guard` and is therefore NOT a guard leaf — so the node would be silently
    # ABSENT from this list rather than present. The membership assertion below
    # discriminates the fix from the defect on its own, without reading the value.
    anonIsDeclared
    && placedIsDeclared
    &&
      c16Facts.nodes == [ "bartack" ]
      ++ placed
      ++ [
        "hemline"
        "hemline/facing"
        "hemline/placket"
        "hemline/placket/eyelet"
        "interfacing"
      ]
      ++ anon
      ++ [
        "selvage"
        "stitch"
        "stitch/trim"
      ]
    &&
      c16Assembled.nodeOrder == [ "bartack" ]
      ++ placed
      ++ [
        "hemline"
        "hemline/facing"
        "hemline/placket"
        "hemline/placket/eyelet"
        "interfacing"
      ]
      ++ anon
      ++ [
        "selvage"
        "stitch"
        "stitch/trim"
        "damask"
        "faille"
        "grosgrain"
        "pewter"
      ]
    && c16Assembled.nodes."hemline/placket".parent == "hemline"
    &&
      c16Assembled.nodes."hemline/placket".decls == {
        description = "Aspect placket";
        key = "hemline/placket";
      }
    &&
      c16Assembled.nodes."hemline/placket".labelledEdges == {
        declares = [ ];
        members = [ ];
      }
    # …and the guard leaf's projection is PINNED rather than left to whatever the
    # `or` fallbacks happen to produce: its `key` is its walk id (a guard record has
    # no `key` of its own) and its `description` is the representable absence. Both
    # arms of the projection above are therefore exercised by this cell, not just the
    # nested-aspect one.
    &&
      c16Assembled.nodes."stitch/trim".decls == {
        description = null;
        key = "stitch/trim";
      }
    &&
      c16Assembled.nodes."stitch/trim".labelledEdges == {
        declares = [ ];
        members = [ ];
      }
    # O3 — containment travels CHILD -> PARENT, for a guard leaf exactly as for a
    # nested aspect: the parent comes from the walk position, not from the record's
    # `meta`, which is what lets a guard leaf (whose `meta.loc` gen-merge stamps) hold
    # an edge at all.
    &&
      c16Union.parentGraph.edges == [
        {
          from = builtins.head placed;
          to = "bartack";
        }
        {
          from = "hemline/facing";
          to = "hemline";
        }
        {
          from = "hemline/placket";
          to = "hemline";
        }
        {
          from = "hemline/placket/eyelet";
          to = "hemline/placket";
        }
        {
          from = builtins.head anon;
          to = "interfacing";
        }
        {
          from = "stitch/trim";
          to = "stitch";
        }
      ]
    # O4 — includes travel under the caller's own label.
    &&
      map (g: g.label) c16Union.edgeGraphs == [
        "declares"
        "members"
      ]
    # O5 — the two contributions are ONE assembly, membership globally declared.
    &&
      c16Assembled.nodes."pewter".labelledEdges == {
        declares = [ ];
        members = [ "stitch" ];
      }
    # den-hoag-zxgan: `bartack.includes`' fourth position is a bare string naming the same target as
    # the first (by-value) position, so `declares` carries the edge TWICE, either side of the placed
    # guard's edge to its own node (den-hoag-42j86) — `edgeIndex`'s own `map`
    # (gen-scope's `build-nodes.nix`) has no dedup step, matching the algebraic graph layer's
    # documented duplicate tolerance (`gen-scope/lib/graph.nix`). `aspect-bartack-barestring-edge.nix`
    # is the cell for the claim that the two positions produce the identical edge.
    &&
      c16Assembled.nodes."bartack".labelledEdges.declares == [
        "hemline/placket"
        (builtins.head placed)
        "hemline/placket"
      ]
    # O6 — the query walks the scope the union produced.
    &&
      c16Follow "hemline" (genScope.wfl.star (genScope.wfl.lit "contains")) == [
        "hemline"
        "hemline/facing"
        "hemline/placket"
        "hemline/placket/eyelet"
      ]
    &&
      # `members` then `contains*` — the host's DECLARED membership followed by
      # containment, so the closure now reaches the guard leaf under `stitch` as well
      # as `stitch` itself. `pewter`'s own `members` edge is still the single one
      # (asserted at O5 below); the second answer is the `contains` step, which is the
      # point of running the star rather than a `members` literal.
      c16Follow "pewter" (
        genScope.wfl.seq [
          (genScope.wfl.lit "members")
          (genScope.wfl.star (genScope.wfl.lit "contains"))
        ]
      ) == [
        "stitch"
        "stitch/trim"
      ]
    &&
      c16Follow "bartack" (
        genScope.wfl.seq [
          (genScope.wfl.lit "declares")
          (genScope.wfl.star (genScope.wfl.lit "contains"))
        ]
      ) == placed
      ++ [
        "hemline/placket"
        "hemline/placket/eyelet"
      ]
    &&
      genGraph.roots (genGraph.forgetLabels c16Lg) == [
        "bartack"
        "damask"
        "faille"
        "grosgrain"
        "hemline"
        "interfacing"
        "pewter"
      ]
    &&
      # `stitch` is no longer a leaf and that is not an omission: its guard leaf is
      # its child, so the containment edge moved the leaf one level down.
      genGraph.leaves (genGraph.forgetLabels c16Lg) == placed
      ++ [
        "damask"
        "faille"
        "grosgrain"
        "hemline/facing"
        "hemline/placket/eyelet"
      ]
      ++ anon
      ++ [
        "selvage"
        "stitch/trim"
      ]
    && genGraph.cycles (genGraph.forgetLabels c16Lg) == [ ]
    # O7 — the selector reads the PUBLISHED parent, not a key split.
    && genSelect.matches (genSelect.descendant {
      ancestor = genSelect.attrs { key = "hemline"; };
      descendant = genSelect.star;
    }) "hemline/placket/eyelet" c16Ctx
    && genSelect.matches (genSelect.child {
      parent = genSelect.attrs { key = "hemline"; };
      child = genSelect.star;
    }) "hemline/placket" c16Ctx
    && !(genSelect.matches (genSelect.child {
      parent = genSelect.attrs { key = "hemline"; };
      child = genSelect.star;
    }) "hemline/placket/eyelet" c16Ctx)
    && genSelect.matches (genSelect.has (genSelect.attrs { key = "hemline/facing"; })) "hemline" c16Ctx
    &&
      c16Ctx.ancestors "hemline/placket/eyelet" == [
        "hemline/placket"
        "hemline"
      ]
    &&
      c16Ctx.children "hemline" == [
        "hemline/facing"
        "hemline/placket"
      ]
    # O8 — `entryFor` is honoured and `sel.kind` is unsupported LOUDLY.
    && !(builtins.tryEval (
      builtins.deepSeq (genSelect.matches (genSelect.kind genValues.schema.thimble) "hemline" c16Ctx) true
    )).success
    && (c16Ctx.data "hemline/placket").__identity.id_hash == c16Facts.nodeData."hemline/placket".id_hash
    && (c16Ctx.data "hemline/placket").__identity.kind == null
    # O9 — oracle 5's instance, armed both ways.
    && c16ArmHand.get "hemline" "children" == { }
    &&
      builtins.attrNames (c16ArmToolkit.get "hemline" "children") == [
        "hemline/facing"
        "hemline/placket"
      ]
    && builtins.attrNames (c16ArmHand.subtreeOf "hemline") == [ "hemline" ]
    &&
      builtins.attrNames (c16ArmToolkit.subtreeOf "hemline") == [
        "hemline"
        "hemline/facing"
        "hemline/placket"
        "hemline/placket/eyelet"
      ]
    && ev.allNodes == c16O5Toolkit.allNodes
    &&
      ev.allNodeIds == [
        "damask"
        "faille"
        "grosgrain"
        "pewter"
        "seam:pewter:grosgrain"
      ]
    && c16O5Toolkit.allNodeIds == ev.allNodeIds
    # comparator control, same run: two genuinely different node sets compare false.
    && (ev.allNodeIds == c16Facts.nodes) == false
  );
}
