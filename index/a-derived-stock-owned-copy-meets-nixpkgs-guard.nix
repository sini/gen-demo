{
  title = "a derived stock-owned copy meets nixpkgs' guard";
  adr = "0039";
  what = "`a-derived-stock-owned-copy-meets-nixpkgs-guard`: `deriveType` over a stock union, and over a stock `attrsOf` inside a stock union, of a gen submodule copied `// { check; verify }` is refused, catchably, in nixpkgs' `lib.evalModules` where nixpkgs refuses the copy raw, while the same derivations without the copy serve the definition evaluated";
}
