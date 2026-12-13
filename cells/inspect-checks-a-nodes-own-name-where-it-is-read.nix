# `inspect-checks-a-nodes-own-name-where-it-is-read` — C25. A node table's row carries `name` (the
# node's id) and `kind` as canonical columns, and a node may carry its own copy: every gen-schema
# instance in this corpus carries `name` equal to its id. A copy that is a string equal to the
# canonical value serves, so this corpus's own `thimble.name` answers. A copy that is not would be
# overwritten at exit 0, so reading that column on that row is refused, on `i.query` and `i.show`
# alike; a query that does not read it answers. The pair is the assertion: the corpus's equal copy
# serves beside a planted unequal one that refuses. Which refusal fired is read on the refusal plane
# (`ci/refusals/a-nodes-own-name-unequal-to-its-id-is-refused-by-name.sh`).
{
  asserts,
  c25Inspect,
  c25Ir,
}:
let
  plain = map (r: removeAttrs r [ "witness" ]);
  refuses = v: !(builtins.tryEval (builtins.deepSeq v true)).success;
  # a planted node whose own `name` is not its id, beside a clean one
  planted = c25Inspect.mkInspector {
    register.thimble = {
      pewter = {
        name = "lustre";
        spool = 1;
      };
      damask.spool = 2;
    };
    relations = { };
    declarations = [ ];
    model = {
      trueAtoms = [ ];
      verdict = _: "false";
    };
    minted = {
      nodes = { };
      edges = [ ];
    };
  };
in
{
  construct = [ "graph-interrogated" ];
  check = asserts (
    # the corpus's own copy equals its id, so the canonical column serves on both entries
    builtins.all (n: (n.attrs.name or n.id) == n.id) c25Ir.facts.nodes
    && builtins.any (n: n.attrs ? name) c25Ir.facts.nodes
    &&
      plain (c25Ir.query "SELECT name FROM thimble") == [
        { name = "damask"; }
        { name = "pewter"; }
      ]
    &&
      c25Ir.show "SELECT name FROM thimble WHERE name = 'pewter'" == [
        { name = "pewter"; }
      ]
    # the planted unequal copy refuses where the column is read, on both entries and in WHERE
    && refuses (planted.query "SELECT name FROM thimble")
    && refuses (planted.show "SELECT name FROM thimble")
    && refuses (planted.show "SELECT spool FROM thimble WHERE name = 'lustre'")
    # …and a query that does not read it answers, as does a row the query does not reach
    &&
      plain (planted.query "SELECT spool FROM thimble") == [
        { spool = 1; }
        { spool = 2; }
      ]
    && planted.show "SELECT name FROM thimble WHERE spool = 2" == [ { name = "damask"; } ]
  );
}
