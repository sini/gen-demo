{
  title = "a declared terminal slot is applied with the terminal's args";
  what = "`a-declared-terminal-slot-is-applied-with-the-terminals-args`: a gen-rules rule contract's `terminals` names a callback position in its fired `realize`; the door puts a nested id there, and the terminal applies it with its own `args` under Nix's pattern semantics, on a door built with `plan` and on the same door without one; `args` at an id naming no slot is refused as `not-a-terminal-slot`, and a slot id without `args` as `terminal-args-absent`";
}
