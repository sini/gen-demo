# `aspect-tree-second-reach-is-an-edge` -- den-hoag-vt1wn. A second reach of one aspect at a tree position
# is an EDGE, never a second node (identity design §2, Q3 and Q5; ADR-0012). The aspects are declared in
# the corpus's grammar and read through `graphFacts`, `flatten` and a bare-string include.
#   E-1 an already-typed aspect placed at another tree position (`lib.alias`) is an `alias` edge from
#       `lib/alias` to `base`, held by `lib`: `lib/alias` is in neither `nodes` nor `flatten`, and an
#       include naming it by string resolves to `base`;
#   E-2 a named value written under itself (`knot.self` is `knot`'s own value) is one node and one `back`
#       edge from `knot/self` to `knot`. Before the edge, the walk recursed without end and the evaluation
#       aborted past `tryEval`.
# Red if the alias is a node again (E-1's absence and edge both flip), or if the back edge is lost (E-2
# aborts the whole check).
{
  asserts,
  genAspects,
  genMerge,
}:
let
  # `closedKeys` off: `lib.alias` and `knot.self` are nested aspects, which the corpus's closed
  # vocabulary (C111) refuses
  cnf = import ../aspect-cnf.nix // {
    closedKeys = false;
  };
  tree =
    body:
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      body
    ]).config.aspects;

  v = tree (
    { config, ... }:
    {
      aspects = {
        base.nixos.marks = [ "base" ];
        lib.alias = config.aspects.base;
        lib.own.nixos.marks = [ "own" ];
        user.includes = [ "lib/alias" ];
      };
    }
  );
  vf = genAspects.graphFacts cnf v;
  e1 =
    !(builtins.elem "lib/alias" vf.nodes)
    && builtins.elem "lib/own" vf.nodes
    && !((genAspects.flatten v) ? "lib/alias")
    &&
      vf.treeEdgesOf.lib == [
        {
          at = "lib/alias";
          kind = "alias";
          target = "base";
        }
      ]
    && vf.rootTreeEdges == [ ]
    && vf.includesOf.user == [ "base" ];

  l = {
    name = "l";
    nixos.marks = [ "knot" ];
    self = l;
  };
  k = tree { aspects.knot = l; };
  kf = genAspects.graphFacts cnf k;
  e2 =
    kf.nodes == [ "knot" ]
    &&
      kf.treeEdgesOf.knot == [
        {
          at = "knot/self";
          kind = "back";
          target = "knot";
        }
      ];
in
{
  construct = [ "an-aspect-reached-twice-in-the-tree-is-one-node-and-an-edge" ];
  check = asserts (e1 && e2);
}
