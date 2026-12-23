{
  title = "a dispatch group closes before the next opens";
  what = "`genDispatch.dispatch { close = …; }`: each group is taken to its fixpoint, by `gen-scope`'s `circular`, before the next group opens, so a rule that tests for an absence reads a settled group and the answer is the same in every rule order; a rule testing for something its own group goes on to write is refused by name";
}
