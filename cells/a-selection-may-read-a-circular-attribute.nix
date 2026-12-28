# `a-selection-may-read-a-circular-attribute` — `loom`'s `children` are the threads its circular
# attribute `closure` gives: it needs `warp`, and `warp` and `weft` need each other. No kind grows a
# node, so the round that settles `closure` takes the registered nodes as they are, and the selection
# may read it: `loom` holds `warp` and `weft`, and `bobbin`, which needs nothing, stays out. Control:
# the same selection written on `imports` gives the same two. Red where the round lists the graph: the
# listing runs the `children` body that asked for the round, an abort `tryEval` does not catch.
{ asserts, genScope }:
let
  needs = {
    loom = [ "warp" ];
    warp = [ "weft" ];
    weft = [ "warp" ];
    bobbin = [ ];
  };
  setOf =
    names:
    builtins.attrNames (
      builtins.listToAttrs (
        map (name: {
          inherit name;
          value = null;
        }) names
      )
    );
  closure =
    genScope.circular
      {
        carrier = {
          bottom = [ ];
          leq = a: b: builtins.all (x: builtins.elem x b) a;
          height = 4;
          quotient = false;
        };
      }
      (
        self: id: _:
        setOf (builtins.concatMap (n: [ n ] ++ self.get n "closure") needs.${id})
      );
  evaluated =
    attributes:
    genScope.eval { } (
      {
        inherit closure;
        children = _: _: { };
        imports = _: _: [ ];
        marks = _: _: [ ];
      }
      // attributes
    ) (genScope.mkRoots { parentGraph = genScope.graph.nodes (builtins.attrNames needs); });
  throughChildren = evaluated {
    children =
      self: id:
      if id != "loom" then
        { }
      else
        builtins.listToAttrs (
          map (name: {
            inherit name;
            value = self.node name;
          }) (self.get id "closure")
        );
  };
  throughImports = evaluated {
    imports = self: id: if id != "loom" then [ ] else self.get id "closure";
  };
  selected = [
    "warp"
    "weft"
  ];
in
{
  construct = [ "a-selection-may-read-a-circular-attribute" ];
  check = asserts (
    throughImports.get "loom" "imports" == selected
    && throughChildren.get "loom" "closure" == selected
    && builtins.attrNames (throughChildren.get "loom" "children") == selected
    && throughChildren.get "bobbin" "closure" == [ ]
  );
}
