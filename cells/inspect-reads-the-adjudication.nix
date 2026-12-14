# `inspect-reads-the-adjudication` — C25, den-hoag-graph-viz-viy69 gate 3. The `adjudication` table is
# the model's own ADR-0020 record as one row: the stable-model criterion's outcome on the program as
# constructed. C5's policy model is total, so its row is `admitted` and labelled `two-valued`, and
# the IR's field is C5's record itself. The control: the corpus's declared half is handed a model
# that records no adjudication, and its table has no row.
{
  asserts,
  c25Ir,
  c25PolicyIr,
  mdl,
}:
{
  construct = [ "graph-interrogated" ];
  check = asserts (
    c25PolicyIr.show "SELECT outcome, valuation, contested, searched FROM adjudication" == [
      {
        outcome = "admitted";
        valuation = "two-valued";
        contested = 0;
        searched = false;
      }
    ]
    && c25PolicyIr.facts.adjudication == { model = mdl.adjudication; }
    # the control: no adjudication recorded, no row
    && c25Ir.show "SELECT outcome FROM adjudication" == [ ]
    && c25Ir.facts.adjudication == { }
  );
}
