# ── a boundary mark withholds at child gathers. gen-scope's `collectionAttr` `"children"` and
# `"siblings"` gather over containment edges, child → parent, letter `parent`, which the CHILD
# authors, so the child's marks decide it (ADR-0026). `loom` lists `warp`, `weft` and `selvage` in
# that order: `warp` is sealed by a mark admitting no label, `weft` by one admitting `parent` alone,
# and `selvage` is unsealed. A sibling is read up the asker's own edge, so the sealed `warp` asks for
# siblings and gets none. `childrenIds`, a listing, still reports `warp`: the tree as built.

{
  genScope,
}:

let
  gatherNodes = {
    loom = {
      id = "loom";
      kind = "fabric";
      parent = null;
      decls = { };
    };
    warp = {
      id = "warp";
      kind = "fabric";
      parent = "loom";
      decls = { };
    };
    weft = {
      id = "weft";
      kind = "fabric";
      parent = "loom";
      decls = { };
    };
    selvage = {
      id = "selvage";
      kind = "fabric";
      parent = "loom";
      decls = { };
    };
  };
  warpSeal = {
    name = "warpSeal";
    admits = _: false;
  };
  weftSeal = {
    name = "weftSeal";
    admits = l: l == "parent";
  };
  gatherScope =
    genScope.eval

      {
        parseParent = id: gatherNodes.${id}.parent;
      }

      {
        children =
          _: id:
          if id == "loom" then
            map
              (c: {
                name = c;
                value = gatherNodes.${c};
              })
              [
                "warp"
                "weft"
                "selvage"
              ]
          else
            [ ];
        imports = _: _: [ ];
        marks =
          _: id:
          if id == "warp" then
            [ warpSeal ]
          else if id == "weft" then
            [ weftSeal ]
          else
            [ ];
      }

      {
        nodes = gatherNodes;
        nodeOrder = [
          "loom"
          "warp"
          "weft"
          "selvage"
        ];
      };

  idAt = _: id: id;
in

{
  childGather = {
    children = genScope.collectionAttr { } "children" idAt gatherScope "loom";
    siblingsOfSelvage = genScope.collectionAttr { } "siblings" idAt gatherScope "selvage";
    siblingsOfWarp = genScope.collectionAttr { } "siblings" idAt gatherScope "warp";
    listing = genScope.childrenIds gatherScope "loom";
  };
}
