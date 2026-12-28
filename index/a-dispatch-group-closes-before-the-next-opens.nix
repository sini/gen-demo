{
  title = "a dispatch group closes before the next opens";
  what = "`genDispatch.dispatch { iterate = …; }`: each group is taken to its fixpoint, by `gen-scope`'s `circular`, before the next group opens, so a rule in a later group that tests for an absence reads a settled group, in either rule order; a rule whose `nac` changes its answer, or whose condition stops holding, while its group runs is refused by name, and so is a call that passes facts on and gives neither `iterate` nor `once`";
}
