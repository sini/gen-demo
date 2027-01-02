# `a-module-functions-result-is-a-module` — what a module function at an aspect returns means the same
# through gen-rules' loader as without it: the modules that `require` and `imports` name beside settings,
# and the rank that `mkForce` and `mkDefault` give the whole configuration. A closure in a required module
# fires. `mkBefore` round a whole configuration, below an `mkIf`, is refused. Before, the loader lost the
# required module and its closure in silence and refused `imports`, `mkForce` and `mkDefault`.

{
  asserts,
  moduleFunctionResult,
  moduleFunctionResultFired,
  moduleFunctionResultOrdered,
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
      force = both [ "own" ];
      default = both [ "plain" ];
    }
    && moduleFunctionResultFired == [ "fired-pewter" ]
    && !moduleFunctionResultOrdered
  );
}
