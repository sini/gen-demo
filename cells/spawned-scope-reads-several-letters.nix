# Three letters leave one spawned node. Looking up its siblings must
# not force the unused third child or the other host's builder.
{ genScope, asserts }:
let
  s = genScope;
  ev =
    s.eval { parseParent = _: "loom"; }
      {
        children = _: _: { };
        marks = _: _: [ ];
        edges-across = _: _: [ "weft" ];
        edges-along = _: _: [ "warp" ];
        edges-up = _: _: [ "loom" ];
      }
      (
        s.mkRoots {
          parentGraph = s.graph.nodes [
            "loom"
            "idle"
          ];
          kindById = {
            loom = "frame";
            idle = "frame";
          };
          decls.loom.tag = "parent";
          kinds = s.mkKinds [
            (s.mkKind { } "thread")
            (s.mkKind {
              below = [ "thread" ];
              spawns.threads = {
                produced = "thread";
                builder =
                  _: id:
                  if id == "idle" then
                    throw "idle frame"
                  else
                    {
                      warp.decls.tag = "long";
                      weft.decls.tag = "cross";
                      spare = throw "unused thread";
                    };
              };
            } "frame")
          ];
        }
      );
  result = s.resolve {
    wf = s.wellFormed {
      alphabet = [
        "across"
        "along"
        "up"
      ];
      expression = "across | along | up";
    };
    dataFilter = n: n.decls.tag;
  } ev "warp";
in
{
  construct = [ "spawn-grows-the-rank-below-keyed-by-identity" ];
  check = asserts (
    map (a: a.value) result.answers == [
      "cross"
      "long"
      "parent"
    ]
  );
}
