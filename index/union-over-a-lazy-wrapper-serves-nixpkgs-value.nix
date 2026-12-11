{
  title = "a union over a lazy wrapper serves nixpkgs' value";
  what = "`union-over-lazy-wrapper`: gen-merge's own `either (lazyAttrsOf (uniq spool)) str`, and the same over `coercedTo str f spool`, `spool` a gen submodule, reads `heddle.k.x` as nixpkgs' value over its own types, where gen-merge aborted uncatchably on `attribute 'value' missing`";
}
