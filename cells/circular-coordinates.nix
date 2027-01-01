{ asserts, genScope }:
let
  roots = genScope.mkRoots {
    parentGraph = genScope.graph.nodes [
      "loom"
      "loom.warp"
    ];
    importGraph = genScope.graph.empty;
    decls = {
      loom = { };
      "loom.warp" = { };
    };
    kindById = { };
  };
  count =
    n:
    genScope.circular
      {
        carrier = {
          bottom = 0;
          leq = a: b: a <= b;
          height = 4;
          quotient = false;
        };
      }
      (
        _: id: _:
        if id == "loom" then n else n + 2
      );
  r = genScope.eval { } {
    children = _: _: { };
    imports = _: _: [ ];
    ply = count 1;
    "warp.ply" = count 2;
  } roots;
in
{
  construct = [ "circular-coordinates" ];
  check = asserts (
    r.get "loom" "warp.ply" == 2
    && r.get "loom.warp" "ply" == 3
    && r.get "loom" "ply" == 1
    && r.get "loom.warp" "warp.ply" == 4
  );
}
