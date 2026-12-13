# `inspect-answers-and-refuses-by-name` — C25, den-hoag-graph-viz-viy69. The query surface answers
# over this graph AND the door refuses a name it does not carry, and the pair is the assertion
# rather than either half. Against a raw row source an unknown table yields `[ ]` at exit 0,
# indistinguishable from "no such edge", so a refusal alone proves nothing without an answer beside
# it. Two refusals are driven: an unknown table, and an unknown LABEL VALUE — the sharp one, a
# well-formed query over a known column whose value nothing publishes. A label this graph does carry
# is the live control on the same door.
#
# C25 — the query surface answers over this graph, and the DOOR refuses a name
# it does not carry. The pair is the assertion: against a raw row source an unknown
# table yields `[ ]` at exit 0, which is indistinguishable from "no such edge", so a
# refusal alone proves nothing without the answer beside it and the answer alone
# proves nothing without the refusal.
#
# `i.query` answers a SET, and each row carries its `witness`: the minimal sets of IR keys, each of
# which alone re-derives the row. Each witnessed answer is asserted twice, apart: its PLAIN display
# (the selected columns, read without forcing a witness) against the rows, and its witnesses
# against the IR keys that re-derive them — an edge row by its edge, a JOIN row by its edge AND the
# thimble node it joined. A multi-row answer is sorted on its column first, since a set has no
# order. An order is outside SPJRU, so `i.query` refuses `ORDER BY`; the ordered display is
# `i.show`, which carries no witness. The refusal is driven here beside the answer `i.show` gives,
# and its NAME is read on the refusal plane
# (`ci/refusals/an-ordered-query-on-the-witness-bearing-surface-is-refused-by-name.sh`).
{
  asserts,
  c25Ir,
  c25Refuses,
}:
let
  edgeKey = label: from: to: {
    edge = label;
    inherit from to;
  };
  # the plain display drops the lazy `witness` attribute without reading it
  plain = map (r: removeAttrs r [ "witness" ]);
  # its control: a planted row whose witness throws, so a display that read it would abort the cell
  planted = [
    {
      src = "pewter";
      dst = "damask";
      witness = throw "gen-demo: the plain display forced a witness";
    }
  ];
  witnesses = map (r: r.witness);
  bySrc = builtins.sort (a: b: a.src < b.src);
  gathers = c25Ir.query "SELECT src, dst FROM edge WHERE label = 'gathers'";
  joinByTable = c25Ir.query "SELECT edge.dst FROM thimble JOIN edge ON edge.src = thimble.name WHERE edge.label = 'gathers'";
  joinByAlias = c25Ir.query "SELECT e.dst FROM thimble t JOIN edge e ON e.src = t.name WHERE e.label = 'gathers'";
  # the JOIN row `damask` is witnessed by the `gathers` edge together with the thimble it joined
  joinWitnesses = [
    [
      [
        (edgeKey "gathers" "pewter" "damask")
        {
          kind = "thimble";
          id = "pewter";
        }
      ]
    ]
  ];
  tacks = bySrc (c25Ir.query "SELECT src FROM edge WHERE label = 'tacks'");
in
{
  construct = [ "graph-interrogated" ];
  check = asserts (
    builtins.deepSeq (plain planted) (
      plain planted == [
        {
          src = "pewter";
          dst = "damask";
        }
      ]
    )
    &&
      plain gathers == [
        {
          src = "pewter";
          dst = "damask";
        }
      ]
    && witnesses gathers == [ [ [ (edgeKey "gathers" "pewter" "damask") ] ] ]
    # the ordered display answers on `i.show`, and the witness-bearing surface refuses the order
    &&
      c25Ir.show "SELECT name FROM thimble ORDER BY name" == [
        { name = "damask"; }
        { name = "pewter"; }
      ]
    && c25Refuses "SELECT name FROM thimble ORDER BY name"
    # a JOIN qualified by TABLE NAME answers the rows its aliased form does (den-hoag-2xriv:
    # the copied executor once answered `[ ]` at exit 0 here); the aliased form is the control
    && plain joinByTable == [ { dst = "damask"; } ]
    && plain joinByAlias == [ { dst = "damask"; } ]
    && witnesses joinByTable == joinWitnesses
    && witnesses joinByAlias == joinWitnesses
    # the unknown TABLE, and the unknown LABEL VALUE — the second is the sharp one,
    # a well-formed query over a known column whose value nothing publishes
    && c25Refuses "SELECT name FROM spindles"
    && c25Refuses "SELECT src FROM edge WHERE label = 'basting'"
    # …and the live control on the same door: a label this graph DOES carry answers
    &&
      plain tacks == [
        { src = "grosgrain"; }
        { src = "pewter"; }
      ]
    &&
      witnesses tacks == [
        [ [ (edgeKey "tacks" "grosgrain" "damask") ] ]
        [ [ (edgeKey "tacks" "pewter" "grosgrain") ] ]
      ]
    &&
      c25Ir.show "SELECT src FROM edge WHERE label = 'tacks' ORDER BY src" == [
        { src = "grosgrain"; }
        { src = "pewter"; }
      ]
  );
}
