{
  title = "an attrs shared key keeps its definers' store contexts";
  adr = "0034";
  what = "`an-attrs-shared-key-keeps-its-definers-store-contexts`: two modules define one key of a gen `types.attrs` option with `==`-equal strings from different `toFile` paths, and the key serves one string carrying 2 contexts, where nixpkgs' `lib.evalModules` over its own `types.attrs` keeps 1";
}
