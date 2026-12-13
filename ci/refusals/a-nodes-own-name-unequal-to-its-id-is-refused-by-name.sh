# shellcheck shell=bash
# ── a node's own name unequal to its id is refused by name (mirrors C25's inspector) ──
# A node table's row carries `name` (the node's id) as a canonical column. A node's own `name` that
# is a string equal to its id serves, as every gen-schema instance's does; any other copy would be
# overwritten at exit 0, so reading the column on that row is refused. The cell
# `inspect-checks-a-nodes-own-name-where-it-is-read` drives THAT it refuses (tryEval); this row reads
# WHICH refusal fired. The unplanted arm is the node's own name equal to its id, answered; the planted
# arm an unequal one, refused by name.
row_a_nodes_own_name_unequal_to_its_id='let
  inspect = (builtins.getFlake (toString ./.)).inputs.gen.lib.framework.inspect;
  i = inspect.mkInspector {
    register.thimble = { pewter = { name = "OWN"; }; };
    relations = { };
    declarations = [ ];
    model = { trueAtoms = [ ]; verdict = _: "false"; };
    minted = { nodes = { }; edges = [ ]; };
  };
in builtins.toJSON (i.show "SELECT name FROM thimble")'
check "T5 a-nodes-own-name-unequal-to-its-id-is-refused-by-name unplanted (an own name equal to the id serves)" \
  "${row_a_nodes_own_name_unequal_to_its_id/OWN/pewter}" 0 "" \
  "$tmpdir/a-nodes-own-name-unequal-to-its-id-green.err" '[{"name":"pewter"}]'
check "T5 a-nodes-own-name-unequal-to-its-id-is-refused-by-name planted   (an unequal own name is refused by name)" \
  "${row_a_nodes_own_name_unequal_to_its_id/OWN/lustre}" 1 \
  "gen-inspect: column 'name' of node 'pewter' (kind 'thimble') is refused: the node carries its own 'name', \"lustre\", which is not its canonical name \"pewter\"" \
  "$tmpdir/a-nodes-own-name-unequal-to-its-id-red.err"
