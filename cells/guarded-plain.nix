# Firing the guard leaves the plain definition subject to its own key check.
{ asserts, guardedPlain }:
{
  construct = [ "a-plain-key-beside-a-guard-is-checked-on-read" ];
  check = asserts (
    guardedPlain.other == "hem"
    && guardedPlain.good == "trim"
    && !(builtins.tryEval guardedPlain.bad).success
  );
}
