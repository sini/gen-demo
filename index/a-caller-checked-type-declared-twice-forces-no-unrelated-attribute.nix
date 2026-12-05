{
  title = "a caller-checked type declared twice forces no unrelated attribute";
  adr = "0039, 0025 item 1, xsfn4";
  what = "`caller-checked-door-forces-no-unrelated-attribute`: a gen `raw` with a caller's check through `mkOptionType`, declared twice in nixpkgs' `lib.evalModules`, serves `{ tag = \"ok\"; boom = abort …; }` as nixpkgs' `addCheck raw` does, serves its clean twin and refuses a value the check rejects; gen-merge aborted, because the door's closure asked membership before the caller's check and membership forced the base's merge of the value whole";
}
