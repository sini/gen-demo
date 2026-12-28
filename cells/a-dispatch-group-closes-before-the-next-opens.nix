# Red at a gen-dispatch without `iterate` (the option is refused), at one that iterates all groups
# together (`raw` appears in `settled`), and at one that serves a same-group absence.
{ asserts, cbgRead }:
{
  construct = [ "a-dispatch-group-closes-before-the-next-opens" ];
  check = asserts (
    cbgRead == {
      settled = [
        "basted"
        "chalk"
        "cloth"
      ];
      reversed = [
        "basted"
        "chalk"
        "cloth"
      ];
      oneGroupRefused = true;
      noModeRefused = true;
      firedOnce = [
        "chalk"
        "cloth"
        "raw"
      ];
      oneGroupControl = [
        "basted"
        "chalk"
        "cloth"
        "raw"
      ];
    }
  );
}
