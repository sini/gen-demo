# shellcheck shell=bash
# ── an ordered query on the witness-bearing surface is refused by name (mirrors C25's inspector) ──
# `i.query` answers a set whose rows carry their minimal why-provenance; an order is outside SPJRU,
# so `ORDER BY` there is refused, naming `i.show`, the display surface that answers it without
# witnesses. The cells `inspect-answers-and-refuses-by-name` and `inspect-reaches-over-the-corpus-graph`
# drive THAT it refuses (tryEval); this row reads WHICH refusal fired. The unplanted arm is the same
# ordered query on `i.show`, answered; the planted arm the query on `i.query`, refused by name.
row_an_ordered_query_on_the_witness_bearing_surface='let
  inspect = (builtins.getFlake (toString ./.)).inputs.gen.lib.framework.inspect;
  i = inspect.mkInspector {
    register.thimble = { pewter = { }; damask = { }; };
    relations = { };
    declarations = [ ];
    model = { trueAtoms = [ ]; verdict = _: "false"; };
    minted = { nodes = { }; edges = [ ]; };
  };
in builtins.toJSON (i.SURFACE "SELECT name FROM thimble ORDER BY name")'
check "T5 an-ordered-query-on-the-witness-bearing-surface-is-refused-by-name unplanted (the order on i.show is answered)" \
  "${row_an_ordered_query_on_the_witness_bearing_surface/SURFACE/show}" 0 "" \
  "$tmpdir/an-ordered-query-on-the-witness-bearing-surface-green.err" '[{"name":"damask"},{"name":"pewter"}]'
check "T5 an-ordered-query-on-the-witness-bearing-surface-is-refused-by-name planted   (the order on i.query is refused by name)" \
  "${row_an_ordered_query_on_the_witness_bearing_surface/SURFACE/query}" 1 \
  "gen-inspect: ORDER BY is refused by the witness-bearing query (\`i.query\`): an order is outside SPJRU, whose answer is a set. Use \`i.show\`" \
  "$tmpdir/an-ordered-query-on-the-witness-bearing-surface-red.err"
