# `inspect-refuses-what-has-no-answer-by-name` — C25. The query surface refuses, where a caller can
# catch it, what has no answer: an ordering of a number against a text, a condition `NULL` makes never
# true, and a `LIKE` pattern that is no text. Before, `size < 'a'` stopped the whole evaluation, and a
# bare `NULL` found the thimble whose finish is the TEXT "NULL". The controls are the same operators
# with an answer: a number against a number, the quoted text, and `NULL` beside a value in a list,
# which matches nothing.
{
  asserts,
  inputs,
}:
let
  ir = inputs.gen.lib.framework.inspect.mkInspector {
    register.thimble = {
      pewter = {
        finish = "matte";
        size = 3;
      };
      damask = {
        finish = "NULL";
        size = 7;
      };
      tin = { };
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
  names = where: map (r: r.name) (ir.show "SELECT name FROM thimble WHERE ${where}");
  refused =
    where:
    !(builtins.tryEval (
      let
        found = names where;
      in
      builtins.deepSeq found found
    )).success;
in
{
  construct = [ "graph-interrogated" ];
  check = asserts (
    builtins.all refused [
      "size < 'a'"
      "finish IN (NULL)"
      "finish LIKE NULL"
      "finish LIKE 5"
    ]
    && names "size < 5" == [ "pewter" ]
    && names "finish IN ('NULL')" == [ "damask" ]
    && names "finish IN ('matte', NULL)" == [ "pewter" ]
  );
}
