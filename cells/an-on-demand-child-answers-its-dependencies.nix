# `an-on-demand-child-answers-its-dependencies` — a kind may grow a child on demand: the child is a real
# node, read by its identifier, that no listing of the nodes names. `loom` grows `bolt` so, and `bolt`
# declares a read of `reel`. Asked for its dependencies, the accessor of `genScope.foldEquations`
# answers its host `loom` and `reel`, so a caller that follows edges from a reader into such a child
# can go on from there. Controls: the child is absent from `nodes` and still evaluates; `wheel` grows
# its own, which declares nothing and answers its host alone; and the listed `shuttle`, which reads
# `bolt`, answers `bolt`. Red where the accessor looks an unlisted id up among the listed ones: the
# declared read then ends in an evaluator abort that `tryEval` does not catch.
{
  asserts,
  genGraph,
  genScope,
}:
let
  grown =
    host:
    genScope.mintNtaId {
      inherit host;
      name = "weave";
      group = "g";
      key = "bolt";
    };
  kinds = genScope.mkKinds [
    (genScope.mkKind { } "yarn")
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
  ];
  equation = name: stratum: kind: compute: {
    inherit
      name
      compute
      stratum
      kind
      ;
    readsAttrs = [ ];
  };
  fold = genScope.foldEquations { } {
    scope = genScope.mkRoots {
      inherit kinds;
      decls = {
        loom.defs = [ { warp = 1; } ];
        wheel.defs = [ { warp = 2; } ];
        reel.defs = [ 3 ];
        shuttle.defs = [ 4 ];
      };
      kindById = {
        loom = "loom";
        wheel = "loom";
        reel = "yarn";
        shuttle = "yarn";
      };
    };
    schedule.equations = {
      children = equation "children" "structural" "nta" (_: _: { });
      imports = equation "imports" "structural" "synthesized" (_: _: [ ]);
      defs = equation "defs" "resolution" "synthesized" (
        self: id:
        let
          d = (self.node id).decls;
        in
        if d ? seed then map (e: e.value) d.seed else d.defs or [ ]
      );
    };
    declaredDependencies = genGraph.mkDeclaredEdges (
      builtins.mapAttrs (_: map (genGraph.mkNodeRef (_: true))) {
        ${grown "loom"} = [ "reel" ];
        shuttle = [ (grown "loom") ];
      }
    );
    parseParent =
      id:
      let
        d = genScope.decodeNta id;
      in
      if d == null then null else d.host;
  };
  inherit (fold.accessor) dependencies nodes;
in
{
  construct = [ "an-on-demand-child-answers-its-dependencies" ];
  check = asserts (
    !(builtins.elem (grown "loom") nodes)
    && fold.eval.get (grown "loom") "defs" == [ 1 ]
    && dependencies "shuttle" == [ (grown "loom") ]
    && dependencies (grown "wheel") == [ "wheel" ]
    &&
      dependencies (grown "loom") == [
        "loom"
        "reel"
      ]
  );
}
