# `warm-unlisted-child-parity`. `loom` grows `bolt` on demand, seeded from its own `defs`; `spool` grows `spool-end`
# only once its `defs` name one. `tailor` declares and reads both and `shop` reads `tailor`; neither child is in the
# node list when the warm pass decides. A warm read of all of them equals a fresh fold's (ADR-0008 item 2).
{
  genScope,
  genGraph,
  genMemo,
  asserts,
}:
let
  bolt = genScope.mintNtaId {
    host = "loom";
    name = "weave";
    group = "g";
    key = "bolt";
  };
  kinds = genScope.mkKinds [
    (genScope.mkKind { } "person")
    (genScope.mkKind {
      nta.weave = _: _: {
        g.bolt = [
          {
            attr = "defs";
            def = 0;
            at = [ "warp" ];
          }
        ];
      };
      ntaOnDemand = [ "weave" ];
    } "loom")
    (genScope.mkKind {
      below = [ "person" ];
      spawns.person = {
        produced = "person";
        builder =
          h: id:
          let
            d = (h.node id).decls.defs;
          in
          if d == [ ] then { } else { "${id}-end".decls.defs = d; };
      };
    } "spool")
  ];
  start = {
    loom.defs = [ { warp = 1; } ];
    spool.defs = [ ];
    tailor.defs = [ ];
    shop.defs = [ ];
  };
  reads = {
    tailor = [
      bolt
      "spool-end"
    ];
    shop = [ "tailor" ];
  };
  equation = stratum: compute: {
    inherit stratum compute;
    kind = "synthesized";
    readsAttrs = [ ];
  };
  fold =
    edit:
    genScope.foldEquations { } {
      scope = genScope.mkRoots {
        inherit kinds;
        decls = start // edit;
        kindById = {
          loom = "loom";
          spool = "spool";
          tailor = "person";
          shop = "person";
        };
      };
      schedule.equations = {
        children = equation "structural" (_: _: { });
        imports = equation "structural" (_: _: [ ]);
        defs = equation "resolution" (
          self: id:
          let
            d = (self.node id).decls;
          in
          if d ? seed then map (e: e.value) d.seed else d.defs
        );
        stock = equation "resolution" (
          self: id:
          map (
            t:
            let
              r = builtins.tryEval (self.get t (if id == "shop" then "stock" else "defs"));
            in
            if r.success then r.value else "none"
          ) (reads.${id} or [ ])
        );
      };
      parseParent =
        id:
        let
          d = genScope.decodeNta id;
        in
        if d != null then
          d.host
        else if id == "spool-end" then
          "spool"
        else
          null;
      declaredDependencies = genGraph.mkDeclaredEdges (
        builtins.mapAttrs (_: map genGraph.mkSpawnedNodeRef) reads
      );
    };
  see = c: {
    tailor = c.eval.get "tailor" "stock";
    shop = c.eval.get "shop" "stock";
  };
  cold = fold { };
  warm = id: decls: see (genMemo.warmOverride { inherit (genScope) foldEquations; } cold id decls);
  both = tailor: {
    inherit tailor;
    shop = [ tailor ];
  };
  loom.defs = [ { warp = 2; } ];
  spool.defs = [ 7 ];
in
{
  construct = [ "a-warm-reader-of-an-unlisted-child-reads-what-a-fresh-fold-reads" ];
  check = asserts (
    see cold == both [
      [ 1 ]
      "none"
    ]
    &&
      see (fold {
        inherit loom;
      }) == both [
        [ 2 ]
        "none"
      ]
    &&
      warm "loom" loom == both [
        [ 2 ]
        "none"
      ]
    &&
      see (fold {
        inherit spool;
      }) == both [
        [ 1 ]
        [ 7 ]
      ]
    &&
      warm "spool" spool == both [
        [ 1 ]
        [ 7 ]
      ]
  );
}
