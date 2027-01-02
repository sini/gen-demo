# `a-module-functions-result-is-a-module` — what a module function at an aspect returns means the same
# through gen-rules' loader as without it: the modules that `require` and `imports` name beside settings. A
# closure in the list of a required module fires. `mkBefore` and `mkForce` round a whole configuration are
# refused by the loader. Before, it lost the required module, its closure and what `mkBefore` stood round in
# silence, and refused `imports`.

{
  asserts,
  moduleFunctionResult,
  moduleFunctionResultFired,
  moduleFunctionResultOrdered,
  moduleFunctionResultOverridden,
}:

let
  both = v: {
    loaded = v;
    without = v;
  };
  brought = both [
    "own"
    "plain"
    "required"
  ];
in
{
  construct = [ "a-module-functions-result-is-a-module" ];
  check = asserts (
    moduleFunctionResult == {
      require = brought;
      imports = brought;
    }
    && moduleFunctionResultFired == [ "fired-pewter" ]
    && !moduleFunctionResultOrdered
    && !moduleFunctionResultOverridden
  );
}
