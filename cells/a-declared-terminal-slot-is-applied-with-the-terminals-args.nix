# `a-declared-terminal-slot-is-applied-with-the-terminals-args`: a rule contract declaring
# `terminals` fires a `realize` whose `target.instantiate` is a nested id, and the terminal applies it
# with its own `args` at each thimble, on a planned door and on the same door with no plan. `args` at
# the rule's root id is refused as `not-a-terminal-slot`, and the slot id without `args` as
# `terminal-args-absent`. Before, gen-rules' door took no `plan` and no `args`, and both calls aborted.

{
  asserts,
  terminalSlotPlanned,
  terminalSlotUnplanned,
}:

let
  at = t: {
    slotIsId = true;
    served = {
      thimble = t;
      names = [
        "modules"
        "pkgs"
      ];
      count = 2;
    };
    noArgs.refused = "terminal-args-absent";
  };
  expected = {
    pewter = at "pewter";
    damask = at "damask";
    argsAtRoot.refused = "not-a-terminal-slot";
  };
in
{
  construct = [ "a-declared-terminal-slot-is-applied-with-the-terminals-args" ];
  check = asserts (terminalSlotPlanned == expected && terminalSlotUnplanned == expected);
}
