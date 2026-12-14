# shellcheck shell=bash
# ── row 24 -- a spawned key colliding with an already-registered node's id (gen-scope, flavor B,
# the registered-ID collision). Exercises flavor (B) alone (spec §2.3): neither (A) (§4.1, open), nor (C) same-host,
# nor (D) cross-host (§4.2, open) are discharged by it. ──
row24Base='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genScope = gen.lib.substrate.scope;
  spawnOf = _self: id: { "KEYNAME" = { id = "KEYNAME"; parent = id; decls = { }; }; };
  kinds = genScope.mkKinds [
    (genScope.mkKind { } "thread")
    (genScope.mkKind {
      below = [ "thread" ];
      spawns.thread.produced = "thread"; spawns.thread.builder = spawnOf;
    } "bolt")
  ];
in builtins.toJSON (genScope.eval { } {
  children = _self: _id: { };
} (genScope.mkRoots {
    parentGraph = genScope.graph.overlay (genScope.graph.node "selvage") (genScope.graph.node "bobbin");
    kindById.selvage = "bolt"; kindById.bobbin = "thread";
    decls.selvage = { }; decls.bobbin = { };
    kinds = kinds;
  })).allNodeIds'
row_spawned_key_colliding_with_an_already_registered_nodes_id="${row24Base//KEYNAME/warp}"
row_spawned_key_colliding_with_an_already_registered_nodes_idplanted="${row24Base//KEYNAME/bobbin}"

# Mirrors `forged-registry-refuses-catchably`'s own idiom exactly: a standalone literal wrapping the PLANTED construction's
# `.allNodeIds` in `tryEval`+`deepSeq`, so `want_stdout CAUGHT` at exit 0 is the only arm that tells a
# caught refusal apart from an uncatchable abort that happens to print similar words.
row_spawned_key_colliding_with_an_already_registered_nodes_idcatch='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genScope = gen.lib.substrate.scope;
  spawnOf = _self: id: { "bobbin" = { id = "bobbin"; parent = id; decls = { }; }; };
  kinds = genScope.mkKinds [
    (genScope.mkKind { } "thread")
    (genScope.mkKind {
      below = [ "thread" ];
      spawns.thread.produced = "thread"; spawns.thread.builder = spawnOf;
    } "bolt")
  ];
in if (builtins.tryEval (builtins.deepSeq (genScope.eval { } {
  children = _self: _id: { };
} (genScope.mkRoots {
    parentGraph = genScope.graph.overlay (genScope.graph.node "selvage") (genScope.graph.node "bobbin");
    kindById.selvage = "bolt"; kindById.bobbin = "thread";
    decls.selvage = { }; decls.bobbin = { };
    kinds = kinds;
  })).allNodeIds "ADMITTED")).success then "ADMITTED" else "CAUGHT"'

check "T5 spawned-key-colliding-with-an-already-registered-nodes-id unplanted (a fresh spawn key, colliding with nothing)" "$row_spawned_key_colliding_with_an_already_registered_nodes_id" 0 "" \
  "$tmpdir/spawned-key-colliding-with-an-already-registered-nodes-id-green.err" '["selvage","warp","bobbin"]'
check "T5 spawned-key-colliding-with-an-already-registered-nodes-id planted   (the spawn key collides with a second registered root's id)" "$row_spawned_key_colliding_with_an_already_registered_nodes_idplanted" 1 \
  "already a registered node's id" \
  "$tmpdir/spawned-key-colliding-with-an-already-registered-nodes-id-red.err"
check "T5 spawned-key-colliding-with-an-already-registered-nodes-id catchable  (the collision refuses CATCHABLY, not by overflowing)" "$row_spawned_key_colliding_with_an_already_registered_nodes_idcatch" 0 "" \
  "$tmpdir/spawned-key-colliding-with-an-already-registered-nodes-id-catch.err" 'CAUGHT'
