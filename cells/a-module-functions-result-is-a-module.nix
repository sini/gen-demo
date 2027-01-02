# `a-module-functions-result-is-a-module` — what a module function at an aspect returns means the same
# through gen-rules' loader as without it: the modules that `require` and `imports` name beside settings. A
# context function in such a module, and `mkBefore` and `mkForce` round a whole configuration, are refused by
# the loader. Before, it lost the required module and what `mkBefore` stood round in silence, and refused
# `imports`.
#
# A guard in the list of `pocket`, beside a guard of `pocket` itself, stands here as it is answered today: refused
# where it is delivered from a plain set, whatever its body says, and served from a function's result. Brought by
# `imports` it is answered as in a function without it. Whoever cures the plain form finds this road beside it.

{
  asserts,
  moduleFunctionResult,
  moduleFunctionResultContext,
  moduleFunctionResultListedGuard,
  moduleFunctionResultOrdered,
  moduleFunctionResultOverridden,
}:

let
  both = v: {
    loaded = v;
    without = v;
  };
  # a list for the two roads through a function, and the refusal of the plain set
  served = list: {
    brought = list;
    function = list;
    plain = null;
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
    &&
      moduleFunctionResultListedGuard == {
        right = served [
          "guard"
          "listed"
          "own"
        ];
        typo = served [
          "guard"
          "own"
        ];
      }
    && !moduleFunctionResultOrdered
    && !moduleFunctionResultOverridden
  );
}
