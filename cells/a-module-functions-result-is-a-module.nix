# `a-module-functions-result-is-a-module` — what a module function at an aspect returns means the same
# through gen-rules' loader as without it: the modules that `require` and `imports` name beside settings. A
# context function in such a module, and `mkBefore` and `mkForce` round a whole configuration, are refused by
# the loader. Before, it lost the required module and what `mkBefore` stood round in silence, and refused
# `imports`.

{
  asserts,
  moduleFunctionResult,
  moduleFunctionResultContext,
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
    && !moduleFunctionResultContext
    && !moduleFunctionResultOrdered
    && !moduleFunctionResultOverridden
  );
}
