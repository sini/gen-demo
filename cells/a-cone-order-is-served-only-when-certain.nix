# `a-cone-order-is-served-only-when-certain` — gen-graph's `coneRank` orders a chosen set of nodes,
# producers first. `cuff` depends on `hem` through `selvedge`. Over `cuff` and `hem` alone the two look
# independent and `cuff` would come first by name, so the order is refused, catchably; with `selvedge`
# in the set it is `hem selvedge cuff`. Control: where `selvedge` leads nowhere, `cuff hem` is certain
# and is served. An update of gen-memo's never needs an edge that leaves its set: `cuff` also reads
# `dye`, which the evaluated context's node list then leaves out, and an edit to `thread` still reaches
# `cuff` and `hem`. Red with a gen-graph that ranks across the gap, and with a gen-memo that hands the
# edge to `dye` to a gen-graph that refuses.
{
  asserts,
  genGraph,
  genMemo,
  lib,
}:
let
  rank =
    selvedge: cone:
    (genGraph.coneRank {
      nodes = [
        "cuff"
        "hem"
        "selvedge"
      ];
      edges =
        id:
        {
          cuff = [ "selvedge" ];
          hem = [ ];
          inherit selvedge;
        }
        .${id};
    } cone).order;
  through = rank [ "hem" ];
  answers = v: (builtins.tryEval (builtins.deepSeq v v)).success;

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
    cuff = [
      "dye"
      "thread"
    ];
    dye = [ ];
    hem = [ "cuff" ];
    thread = [ ];
  };
  sewn = genMemo.evaluate { } engine {
    accessor = {
      nodes = builtins.attrNames reads;
      dependencies = id: reads.${id};
      nodeData = id: id;
      parent = _: null;
    };
    recompute =
      accessor: store: id:
      builtins.concatStringsSep "+" ([ (accessor.nodeData id) ] ++ map (r: store.${r}) reads.${id});
    hashOf = builtins.hashString "sha256";
  };
  withoutDye = sewn // {
    accessor = sewn.accessor // {
      nodes = [
        "cuff"
        "hem"
        "thread"
      ];
    };
  };
  hemAfter = context: (genMemo.propagateEager engine context { thread = "silk"; }).store.hem;
in
{
  construct = [ "a-cone-order-is-served-only-when-certain" ];
  check = asserts (
    !(answers (through [
      "cuff"
      "hem"
    ]))
    &&
      through [
        "cuff"
        "hem"
        "selvedge"
      ] == [
        "hem"
        "selvedge"
        "cuff"
      ]
    &&
      rank
        [ ]
        [
          "cuff"
          "hem"
        ] == [
        "cuff"
        "hem"
      ]
    && hemAfter sewn == "hem+cuff+dye+silk"
    && hemAfter withoutDye == "hem+cuff+dye+silk"
  );
}
