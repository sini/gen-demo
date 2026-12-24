{
  title = "a whole value is judged against a composite type";
  what = "`genMerge.verifyValue` over `attrsOf (listOf (submodule { gusset : int }))`: `{ thimble = [ { gusset = 1; } ]; }` judges `null` and a second entry stating `gusset = \"x\"` judges a string naming `thimble`, the second entry and `gusset`, where the fold serves the first and refuses the second. Over a type whose own `merge` reads a number from its text and has no 22, `{ felt = \"23\"; }` judges `null` and `{ felt = \"22\"; }` does not, as the fold holds 23 for the first and refuses the second";
}
