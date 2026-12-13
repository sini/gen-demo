# `inspect-explains-why-not` — C25, den-hoag-graph-viz-viy69 gate 3. The withdrawn table and
# `i.whyNot`, the dual of `why`, over this corpus's own policy program. The pair is the assertion:
# under the model that asserts `scotched:pewter` the piping edge is withdrawn and `whyNot` names the
# negative literal that blocks its rule; under C5's own model (the control) nothing is withdrawn, the
# same key answers `why` with one derivation, and `whyNot` refuses it because it holds.
{
  asserts,
  c25PolicyIr,
  c25WithdrawnIr,
}:
let
  pipingKey = builtins.toJSON [
    "piping"
    "grosgrain"
    "faille"
  ];
  refuses = v: !(builtins.tryEval (builtins.deepSeq v true)).success;
  withdrawnRows = i: i.show "SELECT src, dst FROM withdrawn";
  refutation = c25WithdrawnIr.whyNot pipingKey;
in
{
  construct = [ "graph-interrogated" ];
  check = asserts (
    withdrawnRows c25WithdrawnIr == [
      {
        src = "grosgrain";
        dst = "faille";
      }
    ]
    && refutation.kind == "rule"
    &&
      map (r: r.unusable) refutation.rules == [
        [
          {
            atom = "scotched:pewter";
            sign = "neg";
            verdict = "true";
          }
        ]
      ]
    # a withdrawn edge is not an edge
    && !(c25WithdrawnIr.facts.origins ? ${pipingKey})
    # the control: C5's own model withdraws nothing, the key holds, `why` answers and `whyNot` refuses
    && withdrawnRows c25PolicyIr == [ ]
    && builtins.length (c25PolicyIr.why pipingKey).derivations == 1
    && refuses (c25PolicyIr.whyNot pipingKey)
  );
}
