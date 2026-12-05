# `aspect-tree-alias-cycle-is-an-edge` -- den-hoag-vt1wn. A typed alias that closes a cycle through its own
# declared node is an `alias` edge to that node in `graphFacts.treeEdgesOf`, and no node: one node, one
# edge, where the walk used to overflow. An acyclic alias elsewhere stays a node with its own walk key
# (`other`, beside K-4's `lib.alias` in `aspect-identity-structured-key`). The tree is cell-local, so no
# shared corpus module declares a cycle and no other cell can read one.
{
  asserts,
  genAspects,
  genMerge,
}:
let
  cnf = import ../aspect-cnf.nix // {
    closedKeys = false;
  };
  t =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      (
        { config, ... }:
        {
          aspects = {
            parent.loop = config.aspects.parent;
            base.nixos.marks = [ "base" ];
            other = config.aspects.base;
          };
        }
      )
    ]).config.aspects;
  f = genAspects.graphFacts cnf t;
  nodes = f.nodes;
  edges = builtins.concatLists (builtins.attrValues f.treeEdgesOf);
  flat = builtins.attrNames (genAspects.flatten t);
  ok =
    nodes == [
      "base"
      "other"
      "parent"
    ]
    &&
      edges == [
        {
          at = "parent/loop";
          kind = "alias";
          target = "parent";
        }
      ]
    && flat == nodes;
in
{
  construct = [ "aspects-identity-is-its-declaring-position-structured" ];
  check = asserts ok;
  limbs = {
    inherit nodes edges flat;
  };
}
