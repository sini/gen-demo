{ genScope, genView }:
let
  resolve =
    (genView.referenceResolution {
      engine = genScope;
      name = "answer";
      wellFormed = node: node.decls ? M;
      project = node: node.decls.M;
      marks = _: [ ];
      localShadowsImport = true;
      transitiveImports = false;
    }).compute;
  run =
    shadow: accumulate:
    let
      roots = genScope.mkRoots {
        parentGraph = genScope.graph.edge {
          from = "n";
          to = "p";
        };
        decls = {
          n = { };
          p.M = "m1";
          m1 = if shadow then { M = "m2"; } else { };
          m2 = { };
        };
      };
      carrier = {
        bottom = [ ];
        leq = a: b: builtins.all (x: builtins.elem x b) a;
        height = 2;
        quotient = false;
      };
      graph = genScope.eval { parseParent = id: roots.nodes.${id}.parent; } {
        children = _: _: { };
        marks = _: _: [ ];
        answer = resolve;
        imports = genScope.circular { inherit carrier; } (
          self: id: previous:
          if id != "n" then
            [ ]
          else
            let
              next = resolve self id;
            in
            if !accumulate then
              [ next ]
            else if builtins.elem next previous then
              previous
            else
              previous ++ [ next ]
        );
      } roots;
    in
    {
      imports = graph.get "n" "imports";
      answer = graph.get "n" "answer";
    };
in
{
  circularLookups = {
    moving = run true false;
    stable = run false false;
    accumulated = run true true;
  };
}
