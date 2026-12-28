# `aspect-foreign-reference` — C16b. The corpus declares a FOREIGN reference — `genAspects.keyRef
# "mill/stitch"`, a third position on `aspects.bartack.includes` — and the cell asserts it is
# published as a REFERENCE and never as an edge: present in `c16Facts.foreignIncludesOf` in the
# declaration's own `{ origin; path; key; }` shape, absent from `c16Facts.includesOf`, and every
# `declares` edge in the assembled contribution naming a member of its `nodes`. `aspect-cnf.nix`
# sets no `providerPrefix`, so this corpus's origin is `[ ]` and the sugar's first segment `mill`
# makes the reference foreign by construction. The population is stated because it IS one: four
# declared positions accounted for exactly once each across the three relations — THREE checked
# edges (den-hoag-zxgan: the by-value first position and the bare-string fourth resolve to the SAME
# node, `hemline/placket`, and the algebraic graph layer keeps a duplicate rather than deduping it —
# `gen-scope/lib/graph.nix`'s own documented tolerance; the placed guard at the second is an
# anonymous parametric node, den-hoag-42j86), and one foreign reference — over eleven vertices and
# five `declares` edges (C113's `interfacing` includes `selvage` and its own
# inline content, a node since den-hoag-8hlo3), with the
# totality control that a node declaring no
# foreign reference is PRESENT with an empty list rather than absent. The declaration was
# UNDECLARABLE before gen-aspects `3b6d41d`: the reference entered
# `includesOf`, became a `declares` edge to a non-member, and `genAssemble`'s
# `requireDeclaredMembership` refused the whole contribution by name.
#
# C16b — A FOREIGN REFERENCE IS PUBLISHED AS A REFERENCE AND NEVER AS AN EDGE.
# The corpus declares `keyRef "mill/stitch"` at `aspects.bartack.includes` (see
# `gen-modules/corpus.nix`): this file carries no `providerPrefix`, so the corpus's
# origin is `[ ]` — gen-link's `self`, "assigned by whoever federates me" — and the
# sugar's origin is its first segment, `mill`. gen-aspects cannot check that reference
# and no longer pretends to: it leaves `includesOf`, which now carries ONLY edges the
# library checked, and arrives in `foreignIncludesOf` in the declaration's own
# `{ origin; path; key; }` shape.
#
# ★ THIS DECLARATION WAS UNWRITABLE BEFORE. With the reference in `includesOf` it
# became a `declares` edge whose `to` is no vertex of this graph, and gen-assemble's
# `requireDeclaredMembership` refused the whole contribution by name. The cell is
# therefore red against the previous gen-aspects for two independent reasons: the
# relation it reads did not exist, and the corpus it reads did not evaluate.
#
# ★★ CARDINALITY IS STATED BECAUSE THE POPULATION IS TINY. The corpus carries two
# `includes` lists. `bartack.includes` holds FOUR positions — two checked edges to the
# same target, one to the placed guard's own node, one foreign reference. C113's `interfacing.includes` holds
# TWO — one checked edge to `selvage`, and the inline content gen-aspects makes of
# `interfacing`'s second, function definition (`gen-modules/interfacing.nix`). Clause 3
# below is a universal over a population of FIVE edges across ELEVEN vertices, and a run
# that did not say so would be reporting a vacuous truth. Every figure here was read off
# this corpus, not copied — `stitch/trim` is the guard leaf den-hoag-sezf's witness 2
# declares, and the totality control below covers it like any other node.
{
  asserts,
  c16AspectGraph,
  c16Assembled,
  c16Facts,
  genValues,
}:
let
  # den-hoag-42j86: the guard at `bartack.includes` position 1 is an anonymous parametric node, an edge.
  placed = builtins.head (
    builtins.filter (n: builtins.match "bartack/includes/.*" n != null) c16Facts.nodes
  );
in
{
  construct = [ "foreign-reference" ];
  check = asserts (
    # O6a — the reference is PUBLISHED, in the declaration's own shape. Structured, not
    # a rendered "mill/stitch": the qualifier is recoverable without re-splitting a
    # string, which is the second source the relation exists to avoid.
    c16Facts.foreignIncludesOf."bartack" == [
      {
        origin = [ "mill" ];
        path = [ "stitch" ];
        key = "stitch";
      }
    ]
    # O6b — and it is NOT an edge. `includesOf` carries only the references this library
    # COULD check, and nothing else; the foreign one did not merely fail to resolve, it
    # is not in this relation at all. It carries the placed guard's node, and the local one TWICE: the
    # by-value first position and the bare-string fourth both resolve to `hemline/placket`,
    # and `includesOf` is built by a plain `map` with no dedup — a genuine duplicate, not
    # a defect (`cells/aspect-bartack-barestring-edge.nix` is the cell for that claim).
    &&
      c16Facts.includesOf."bartack" == [
        "hemline/placket"
        placed
        "hemline/placket"
      ]
    && c16Facts.unresolvedIncludesOf."bartack" == [ ]
    && !(builtins.elem "mill/stitch" c16Facts.includesOf."bartack")
    # CONTROL: the relation is TOTAL over `nodes` — a node with no foreign reference is
    # PRESENT with an empty list, so an absent key and "none declared" are not the same
    # answer, and O6a above cannot be read as "the only key that exists".
    && builtins.attrNames c16Facts.foreignIncludesOf == c16Facts.nodes
    && c16Facts.foreignIncludesOf."stitch" == [ ]
    # O6c — EVERY `declares` edge in the assembled contribution names a MEMBER. This is
    # the widening `danglingIncludeRefusal` names and `requireDeclaredMembership`
    # catches, asserted here at the contribution gen-demo actually builds.
    && builtins.all (
      e: builtins.elem e.from c16AspectGraph.nodes && builtins.elem e.to c16AspectGraph.nodes
    ) (builtins.head c16AspectGraph.edgeGraphs).graph.edges
    # CARDINALITY, all four figures from this corpus's own evaluation. `bartack`'s four
    # declared positions are accounted for EXACTLY ONCE across the three relations, so
    # neither clause above can pass by a position having been dropped.
    && builtins.length (builtins.head c16AspectGraph.edgeGraphs).graph.edges == 5
    && builtins.length c16AspectGraph.nodes == 11
    # den-hoag-8hlo3: the fourth edge is `interfacing`'s to its own inline content, now a node
    && builtins.any (
      e: e.from == "interfacing" && builtins.match "interfacing/includes/.*" e.to != null
    ) (builtins.head c16AspectGraph.edgeGraphs).graph.edges
    && builtins.length (builtins.concatLists (builtins.attrValues c16Facts.foreignIncludesOf)) == 1
    && builtins.length genValues.aspects.bartack.includes == 4
    &&
      (
        builtins.length c16Facts.includesOf."bartack"
        + builtins.length c16Facts.foreignIncludesOf."bartack"
        + builtins.length c16Facts.unresolvedIncludesOf."bartack"
      ) == 4
    # And the assembled view is UNMOVED by the foreign declaration: `bartack` declares
    # exactly its three checked positions. The reference was added without widening the graph.
    &&
      c16Assembled.nodes."bartack".labelledEdges.declares == [
        "hemline/placket"
        placed
        "hemline/placket"
      ]
  );
}
