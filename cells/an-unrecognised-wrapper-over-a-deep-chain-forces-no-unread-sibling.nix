# `an-unrecognised-wrapper-over-a-deep-chain-forces-no-unread-sibling` — den-hoag-6fgnq §2.3a (ADR-0025
# item 1). nixpkgs' `uniq` over `lazyAttrsOf` four deep, and nixpkgs' `coercedTo` over `attrsOf` two deep of
# `listOf`, each over a gen submodule, are containers outside the six gen-merge re-homes, so the chain
# below them is threaded and keyed one level at a time: every level whose element may nest is a node, and
# a key is folded only where it is read. Each record's "may it nest" is read off the one walk its parent
# already took, so the chain's suffix is walked once per chain, not once per level. The read key serves
# nixpkgs' value while its sibling `b`, whose element throws, is never forced; nixpkgs reads the same.
{
  asserts,
  genMerge,
  lib,
}:
let
  t = genMerge.types;
  np = lib.types;
  sub = t.submodule { options.x = genMerge.mkOption { type = t.int; }; };
  npSub = np.submodule { options.x = lib.mkOption { type = np.int; }; };
  pow =
    k: f: x:
    if k == 0 then x else f (pow (k - 1) f x);
  wrap = v: { a = v; };
  def = d: leaf: {
    a = pow (d - 1) wrap leaf;
    b = pow (d - 1) wrap (throw "an unread sibling was forced");
  };
  gen =
    type: v:
    (genMerge.evalModuleTree { } [
      {
        options.o = genMerge.mkOption { inherit type; };
        config.o = v;
      }
    ]).config.o.a;
  stock =
    type: v:
    (lib.evalModules {
      modules = [
        {
          options.o = lib.mkOption { inherit type; };
          config.o = v;
        }
      ];
    }).config.o.a;
  serves =
    mk: d: leaf:
    let
      v = gen (mk sub) (def d leaf);
    in
    (builtins.tryEval (builtins.deepSeq v true)).success && v == stock (mk npSub) (def d leaf);
in
{
  construct = [ "unrecognised-container-threads-to-a-nested-tree" ];
  check = asserts (
    serves (S: np.uniq (pow 4 np.lazyAttrsOf S)) 4 { x = 7; }
    && serves (S: np.coercedTo np.str (_: { }) (pow 2 np.attrsOf (np.listOf S))) 2 [ { x = 7; } ]
  );
}
