{ asserts, genProgram }:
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
  read =
    a: b:
    let
      rules = declare a ++ declare b;
      model = genProgram.model {
        program = genProgram.program cloth rules;
        interpretation = [ ];
        complete = true;
        prior = null;
      };
      edges = genProgram.ruleEdges model rules;
    in
    builtins.length edges.reached == 1
    && builtins.length edges.promoted == 1
    && kept (builtins.head edges.reached).label
    && kept (builtins.head edges.promoted).kind
    && builtins.length edges.declined == 1
    && kept (builtins.head edges.declined).label;
in
{
  construct = [ "agreeing-rules-keep-both-store-dependencies" ];
  check = asserts (
    builtins.length (builtins.attrNames dependencies) == 2 && read warp weft && read weft warp
  );
}
