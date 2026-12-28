# `a-queued-edit-survives-the-next-operation` — in gen-memo an edit may stay queued. `thread` is edited
# to `silk` with `applyDelta` and nothing is recomputed yet; `hem` reads `cuff`, which reads `thread`.
# Then another operation touches `bobbin` alone: `retract` removes it, `applyEdgeDelta` lets it read
# `thread`, `propagateEager` and `restabilize` edit its data. Each settles the queue with its own act, so
# `hem` holds the silk, and `bobbin` is as that operation leaves it. Controls: `propagate`, which only
# settles, gives the same `hem`, and with nothing queued each operation keeps the old thread. Red where
# an operation recomputes for its own edit alone: `hem` keeps the old thread and the edit is gone.
{
  asserts,
  genMemo,
  lib,
}:
let
  engine.schedule =
    {
      accessor,
      domain,
      base,
      recompute,
      isClean,
    }:
    lib.fix (
      s:
      let
        view = base // s;
      in
      lib.genAttrs domain (id: if isClean id then base.${id} else recompute accessor view id)
    );
  reads = {
    bobbin = [ ];
    cuff = [ "thread" ];
    hem = [ "cuff" ];
    thread = [ ];
  };
  sewn = genMemo.evaluate { } engine {
    accessor = {
      nodes = builtins.attrNames reads;
      dependencies = id: reads.${id};
      nodeData = id: if id == "thread" then "cotton" else id;
      parent = _: null;
    };
    recompute =
      accessor: store: id:
      builtins.concatStringsSep "+" (
        [ (accessor.nodeData id) ] ++ map (r: store.${r}) (accessor.dependencies id)
      );
    hashOf = builtins.hashString "sha256";
  };
  queued = genMemo.applyDelta sewn "thread" "silk";
  operations = {
    retract = context: genMemo.retract engine context "bobbin" null;
    applyEdgeDelta = context: genMemo.applyEdgeDelta engine context "bobbin" [ "thread" ];
    propagateEager = context: genMemo.propagateEager engine context { bobbin = "tin"; };
    restabilize =
      context: genMemo.restabilize engine (context // { fixpoint.lattices = { }; }) "bobbin" "tin";
  };
  after =
    context:
    builtins.mapAttrs (
      _: operation:
      let
        inherit (operation context) store;
      in
      [
        store.hem
        (store.bobbin or "gone")
      ]
    ) operations;
  expected = thread: {
    retract = [
      "hem+cuff+${thread}"
      "gone"
    ];
    applyEdgeDelta = [
      "hem+cuff+${thread}"
      "bobbin+${thread}"
    ];
    propagateEager = [
      "hem+cuff+${thread}"
      "tin"
    ];
    restabilize = [
      "hem+cuff+${thread}"
      "tin"
    ];
  };
in
{
  construct = [ "a-queued-edit-survives-the-next-operation" ];
  check = asserts (
    after queued == expected "silk"
    && (genMemo.propagate engine queued).store.hem == "hem+cuff+silk"
    && after sewn == expected "cotton"
  );
}
