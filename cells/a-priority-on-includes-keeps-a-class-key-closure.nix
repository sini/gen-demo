# `a-priority-on-includes-keeps-a-class-key-closure` — `includes = mkForce [ binding ]` beside a class-key
# closure over `bobbin`, and `mkDefault [ binding ]` in one definition beside the closure in another:
# each thimble supplying a bobbin receives `binding`'s stitches and its own bobbin's, `faille` receives
# `binding`'s alone, with or without the loader's has-lift bit. Before, the lifted node shared
# `includes`' priority: `mkForce` dropped the closure's stitches and `mkDefault` dropped `binding`'s.

{
  asserts,
  forcedInclude,
  forcedIncludeWithBit,
  defaultedInclude,
  defaultedIncludeWithBit,
}:

let
  expected = {
    pewter = [
      "binding"
      "hem-spool"
    ];
    damask = [
      "binding"
      "hem-reel"
    ];
    faille = [ "binding" ];
  };
in
{
  construct = [ "a-priority-on-includes-keeps-a-class-key-closure" ];
  check = asserts (
    forcedInclude == expected
    && forcedIncludeWithBit == expected
    && defaultedInclude == expected
    && defaultedIncludeWithBit == expected
  );
}
