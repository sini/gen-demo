# `inspect-reaches-over-the-corpus-graph` — C54. Reachability over this corpus's own graph, through
# the hub's `framework` bucket: `pewter` reaches `damask` over `tacks` only through `grosgrain`, a
# second hop the non-recursive edge query cannot see, so the pair — the closure beside the one-hop
# answer — is the assertion. The graph walk, gen-scope's `resolve` over the IR's lifted scope, is the
# second arm and must agree. `faille` is the node
# no declared edge reaches, so it appears in no row whose source is another node. One `why` names
# the edge that carries the second hop. At a hub pinning a gen-inspect with no program route, the
# same query refuses `reaches` by name.
#
# `i.query` answers a set whose rows carry their `witness`, and refuses `ORDER BY` (an order is
# outside SPJRU); the ordered answer is `i.show`'s, and the witness-bearing set is asserted beside
# it, apart: sorted on `dst`, its plain display (read without forcing a witness) is `i.show`'s rows,
# and `damask`'s one witness is the two-hop path itself — `tacks` pewter→grosgrain AND grosgrain→damask, the second
# hop the edge query cannot see. The non-recursive edge row is witnessed by its one edge.
{
  asserts,
  c25Ir,
  c25Refuses,
  genScope,
}:
let
  reaches = c25Ir.show "SELECT dst FROM reaches WHERE src = 'pewter' AND via = 'tacks' ORDER BY dst";
  reachesWitnessed = builtins.sort (a: b: a.dst < b.dst) (
    c25Ir.query "SELECT dst FROM reaches WHERE src = 'pewter' AND via = 'tacks'"
  );
  tacks = from: to: {
    edge = "tacks";
    inherit from to;
  };
  # the plain display drops the lazy `witness` attribute without reading it; its control is a
  # planted row whose witness throws, which the display must leave unforced
  plain = map (r: removeAttrs r [ "witness" ]);
  planted = [
    {
      dst = "damask";
      witness = throw "gen-demo: the plain display forced a witness";
    }
  ];
  oneHop = c25Ir.query "SELECT dst FROM edge WHERE src = 'pewter' AND label = 'tacks'";
in
{
  construct = [ "reachability-over-the-corpus-graph" ];
  check = asserts (
    reaches == [
      { dst = "damask"; }
      { dst = "grosgrain"; }
      { dst = "pewter"; }
    ]
    && builtins.deepSeq (plain planted) (plain planted == [ { dst = "damask"; } ])
    # …the witness-bearing set: its plain display is the same rows, and `damask` is witnessed by
    # the two-hop path
    && plain reachesWitnessed == reaches
    # …every row's witnesses, in `dst` order: `damask` by the two-hop path; `grosgrain` by its one
    # edge; `pewter`, the reflexive row, by its domain membership — any edge touching it, or its node
    &&
      map (r: r.witness) reachesWitnessed == [
        [
          [
            (tacks "grosgrain" "damask")
            (tacks "pewter" "grosgrain")
          ]
        ]
        [ [ (tacks "pewter" "grosgrain") ] ]
        [
          [
            {
              edge = "gathers";
              from = "pewter";
              to = "damask";
            }
          ]
          [ (tacks "pewter" "grosgrain") ]
          [
            {
              kind = "thimble";
              id = "pewter";
            }
          ]
        ]
      ]
    # …and `i.query` refuses the order by design, where `i.show` answered it
    && c25Refuses "SELECT dst FROM reaches WHERE src = 'pewter' AND via = 'tacks' ORDER BY dst"
    # …the non-recursive fragment, same question: the second hop is what recursion adds
    && plain oneHop == [ { dst = "grosgrain"; } ]
    && map (r: r.witness) oneHop == [ [ [ (tacks "pewter" "grosgrain") ] ] ]
    # the graph walk, `tacks*` from pewter, agrees
    &&
      map (d: { inherit d; }) (
        builtins.sort builtins.lessThan (
          map (a: a.node)
            (genScope.resolve {
              wf = genScope.wellFormed {
                alphabet = c25Ir.facts.labels;
                expression = genScope.wfl.star (genScope.wfl.lit "tacks");
              };
              dataFilter = _: true;
            } c25Ir.facts.graph "pewter").answers
        )
      ) == map (r: { d = r.dst; }) reaches
    &&
      builtins.filter (r: r.dst == "faille" && r.src != "faille") (
        c25Ir.query "SELECT src, dst FROM reaches WHERE via = '*'"
      ) == [ ]
    &&
      map (d: d.rule.pos)
        (c25Ir.why (
          builtins.toJSON [
            "reaches"
            "tacks"
            "pewter"
            "damask"
          ]
        )).derivations == [
        [
          (builtins.toJSON [
            "reaches"
            "tacks"
            "pewter"
            "grosgrain"
          ])
          (builtins.toJSON [
            "tacks"
            "grosgrain"
            "damask"
          ])
        ]
      ]
  );
}
