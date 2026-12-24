# `inspect-reads-a-missing-column-as-null` — C25, den-hoag-fsl78. The query surface reads null by
# SQL's rule: a missing attribute reads as null, a comparison with null is never true, nulls never
# join, and `IS NULL` / `IS NOT NULL` select those rows. The subject is three thimbles and two
# bobbins where `tin` and `reel-2` carry no `finish`. Before the rule, `finish != 'matte'` kept `tin`,
# `tin` joined `reel-2` on their two missing finishes, and `finish > 'a'` aborted the whole query.
# Both entries are read: `show`, and `query` with its witness dropped. The control is `finish =
# 'matte'`, a comparison no null row could ever satisfy, answering as it always did.
{
  asserts,
  inputs,
}:
let
  ir = inputs.gen.lib.framework.inspect.mkInspector {
    register = {
      thimble = {
        pewter.finish = "matte";
        damask.finish = "gloss";
        tin = { };
      };
      bobbin = {
        reel-1.finish = "matte";
        reel-2 = { };
      };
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
  names = map (r: r.name);
in
{
  construct = [ "graph-interrogated" ];
  check = asserts (
    names (ir.show "SELECT name FROM thimble WHERE finish != 'matte'") == [ "damask" ]
    &&
      names (ir.show "SELECT name FROM thimble WHERE finish > 'a'") == [
        "damask"
        "pewter"
      ]
    &&
      names (ir.show "SELECT t.name FROM thimble t JOIN bobbin b ON b.finish = t.finish") == [
        "pewter"
      ]
    && names (ir.show "SELECT name FROM thimble WHERE finish IS NULL") == [ "tin" ]
    &&
      names (ir.show "SELECT name FROM thimble WHERE finish IS NOT NULL") == [
        "damask"
        "pewter"
      ]
    && names (ir.query "SELECT name FROM thimble WHERE finish != 'matte'") == [ "damask" ]
    # the control: no null row could satisfy it, before the rule or after
    && names (ir.show "SELECT name FROM thimble WHERE finish = 'matte'") == [ "pewter" ]
  );
}
