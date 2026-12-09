{
  title = "two attrListOf items are two declarations";
  adr = "0025, 0034";
  what = "`two-attrlistof-includes-are-two-nodes`: nixpkgs' stock `attrListOf` over the aspect submodule merges each item over one definition, and two items each hold one unnamed include element; the export bridge's one-seed root carries the definition's declaration coordinate, so the two are two keys, two ids and two `graphFacts` nodes, while two function-valued items share one id and are refused by name";
}
