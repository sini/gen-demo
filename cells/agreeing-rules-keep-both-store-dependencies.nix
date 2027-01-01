{
  asserts,
  genProgram,
  genAlgebra,
  inputs,
}:
let
  thread = name: builtins.substring 0 0 (builtins.toFile name name) + "thread";
  warp = thread "warp";
  weft = thread "weft";
  dependencies = builtins.getContext (warp + weft);
  kept = s: s == "thread" && builtins.getContext s == dependencies;
  cloth = [
    "loom"
    "reed"
  ];
  declare = text: [
    {
      head = "edge";
      relata = cloth;
      label = text;
    }
    {
      head = "return";
      relata = [
        "reed"
        "loom"
      ];
      label = text;
      pos = [ "blocked" ];
    }
    {
      head = "tie";
      relata = {
        from = "loom";
        to = "reed";
      };
      promote = text;
    }
  ];
  solve =
    rules:
    genProgram.ruleEdges (genProgram.model {
      program = genProgram.program cloth rules;
      interpretation = [ ];
      complete = true;
      prior = null;
    }) rules;
  t = (genAlgebra.term inputs.gen.lib.substrate.identity.hashIdentity).term;
  member =
    kind:
    genProgram.emit {
      ctor = "member";
      inherit kind;
      payload = { };
    };
  names = {
    fact = v: {
      head = "woven";
      relata = cloth;
      label = v.kind;
    };
    abnormal = _: {
      head = "snag";
      relata = [ ];
    };
  };
  read =
    a: b:
    let
      edges = solve (declare a ++ declare b);
      body = genProgram.body {
        name = "weave";
        declared = null;
        clauses = [
          (member a)
          (member b)
        ];
      };
      fired = genProgram.instanceDeclarations names [
        {
          inherit body;
          context = { };
          at = "loom";
          when = t.always;
        }
      ];
      woven = (solve fired.declarations).reached;
    in
    builtins.length edges.reached == 1
    && builtins.length edges.promoted == 1
    && kept (builtins.head edges.reached).label
    && kept (builtins.head edges.promoted).kind
    && builtins.length edges.declined == 1
    && kept (builtins.head edges.declined).label
    && builtins.length (builtins.attrNames fired.firings) == 1
    && kept (builtins.head (builtins.attrValues fired.firings)).kind
    && builtins.length woven == 1
    && kept (builtins.head woven).label;
in
{
  construct = [ "agreeing-rules-keep-both-store-dependencies" ];
  check = asserts (
    builtins.length (builtins.attrNames dependencies) == 2 && read warp weft && read weft warp
  );
}
