# `function-pattern-shape-is-read` — gen-prelude's `patternOf`, reached through the
# hub's `substrate.prelude` bucket, reads a function's pattern shape: named, set with or without an
# ellipsis, or primop, functor-aware like `functionArgs`. It tells `{ ... }:` from `x:` and `{ }:`,
# which `functionArgs` reads alike as `{ }`. `wholeArgumentBound` tells `args@{ a, ... }:` from
# `{ a, ... }:`: only the first can see more than the names it asks for. Red if the hub's prelude has no `patternOf` or any
# record departs from the hand-written one.
{ asserts, inputs }:
let
  prelude = inputs.gen.lib.substrate.prelude;
  read = prelude.patternOf;
in
{
  construct = [ "function-pattern-shape-is-read" ];
  check = asserts (
    prelude ? patternOf
    &&
      read (x: x) == {
        kind = "named";
        ellipsis = false;
        wholeArgumentBound = true;
        formals = { };
      }
    &&
      read ({ }: 1) == {
        kind = "set";
        ellipsis = false;
        wholeArgumentBound = false;
        formals = { };
      }
    &&
      read ({ a, ... }: a) == {
        kind = "set";
        ellipsis = true;
        wholeArgumentBound = false;
        formals = {
          a = false;
        };
      }
    &&
      read { __functor = self: { a }: a; } == {
        kind = "set";
        ellipsis = false;
        wholeArgumentBound = false;
        formals = {
          a = false;
        };
      }
    &&
      read builtins.map == {
        kind = "primop";
        ellipsis = false;
        wholeArgumentBound = false;
        formals = { };
      }
    # the distinction `functionArgs` cannot make
    && prelude.functionArgs ({ ... }: 1) == prelude.functionArgs (x: x)
    && read ({ ... }: 1) != read (x: x)
    # a distinction `formals` cannot make either, told whatever the name is
    && prelude.functionArgs (args@{ a, ... }: args) == prelude.functionArgs ({ a, ... }: a)
    && (read (args@{ a, ... }: args)).wholeArgumentBound
    && (read ({ a, ... }@other: other)).wholeArgumentBound
    && !(read ({ a, ... }: a)).wholeArgumentBound
  );
}
