{
  title = "an open child has no declaration address";
  adr = "0012, 0033";
  what = "`an-open-childs-declaration-address-is-refused-and-its-value-served`: below an open root (nixpkgs' `attrsOf` over a `//` copy of gen's `submodule`, its merge overridden to itself) the foreign merge folds each child once per call, so the graph never identifies it; a copy whose `nests` reads `declAt` is refused there, its twin that reads no address is served the child's value, and on the stock `attrsOf` the same read returns the child's address";
}
