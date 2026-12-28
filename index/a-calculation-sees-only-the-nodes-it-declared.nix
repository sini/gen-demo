{
  title = "a calculation sees only the nodes it declared";
  what = "`a-calculation-sees-only-the-nodes-it-declared`: through an engine of the corpus's own, `hem` declares `cuff` (reads 1) and asks about the undeclared node `welt` (10): `store.welt or 0` reads 0 and `store ? welt` reads false; a field the engine lays on the store does not arrive (`store.limit or 99` reads 99), one laid on the accessor does (`acc.limit or 99` reads 5)";
}
