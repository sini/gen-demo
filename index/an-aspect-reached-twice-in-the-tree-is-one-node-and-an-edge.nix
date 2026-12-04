{
  title = "an aspect reached twice in the tree is one node and an edge";
  adr = "0012, 0025 item 1, 0cmbt §2 Q3 and Q5, vt1wn";
  what = "`aspect-tree-second-reach-is-an-edge`: an already-typed aspect placed at a second tree position (`lib.alias = config.aspects.base`) is no node and no `flatten` key: `lib/alias` is absent from `graphFacts`' `nodes`, `lib` holds one `alias` edge to `base` in `treeEdgesOf`, and a bare-string include of `lib/alias` resolves to `base`; a named value written under itself (`knot = l`, `l = { name = \"l\"; self = l; }`) is one node `knot` and one `back` edge from `knot/self` to it, where the walk used to recurse without end";
}
