{
  title = "a foreign type whose functor aborts is served with its functor unread";
  what = "`foreign-type-whose-functor-aborts-is-served-unread`: a nixpkgs `mkOptionType` record whose `functor` names a binding the lib does not export (the shape of nixos-26.11's autorandr `matrixOf`) is served at nixpkgs' value under `nullOr`, under a nixpkgs submodule's option and under gen's own `listOf`, its functor never forced: gen forces no foreign metadata nixpkgs' evaluation of the same declarations never reads (forcing inclusion: a check reachable only through a foreign record's unread functor payload is not covered, and its value is nixpkgs' own)";
}
