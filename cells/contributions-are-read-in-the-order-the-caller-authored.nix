# `contributions-are-read-in-the-order-the-caller-authored` — gen-graph's `orderedContributions`
# over an explicit accessor record: a node list, a comparator and two closures, with no scope graph.
# The comparator ranks `warp/indigo` before `warp/ecru`, so `weft`'s pull of its peer `warp` reads
# warp's exposed children in that order, not in byte order or enumeration order, and the two
# authored `linen` threads stay two. On the `faults` channel `loom` receives `warp/indigo`'s push
# through its source transform, `warp/indigo` has fired, and `warp/ecru`, which inherits and is
# unbound, reads `warp`'s fault. A node listed twice is refused, catchably. Red if the relation
# orders by enumeration, collapses equal payloads, sorts payloads, or admits the repeated node.
{
  asserts,
  genGraph,
}:
let
  pos =
    x:
    {
      loom = 0;
      warp = 1;
      "warp/indigo" = 2;
      "warp/ecru" = 3;
      weft = 4;
    }
    .${x};
  parent =
    s:
    if s == "loom" then
      null
    else if s == "warp/ecru" || s == "warp/indigo" then
      "warp"
    else
      "loom";
  raw =
    s: ch: _:
    {
      threads = {
        "warp/ecru" = [ "linen" ];
        "warp/indigo" = [
          "silk"
          "linen"
        ];
        weft = [ "wool" ];
      };
      faults = {
        "warp/indigo" = [ "frayed" ];
        warp = [ "warp-wide" ];
      };
    }
    .${ch}.${s} or [ ];
  frays = t: if t == "warp/indigo" then (r: r == "loom") else null;
  acc = {
    nodes = [
      "warp/ecru"
      "weft"
      "loom"
      "warp/indigo"
      "warp"
    ];
    lessThan = a: b: pos a < pos b;
    inherit parent raw;
    group = parent;
    decls =
      ch: s:
      if ch == "threads" then
        (
          if s == "warp" then
            [ { expose = true; } ]
          else if s == "weft" then
            [
              {
                pull = {
                  group = "peers";
                  accepts = t: t == "warp";
                };
              }
            ]
          else
            [ ]
        )
      else if s == "loom" then
        [
          {
            push = {
              fire = frays;
              transform = t: m: "${t}: ${m}";
            };
          }
        ]
      else if s == "warp/ecru" then
        [ { "inherit" = true; } ]
      else
        [ ];
    emits = ch: if ch == "faults" then [ { fire = frays; } ] else [ ];
    present = s: ch: raw s ch null != [ ];
    inheritArgs = _: a: a;
  };
  threads = genGraph.orderedContributions acc "threads";
  faults = genGraph.orderedContributions acc "faults";
  refused = v: !(builtins.tryEval (builtins.deepSeq v true)).success;
in
{
  construct = [ "contributions-are-read-in-the-order-the-caller-authored" ];
  check = asserts (
    threads.weft.read { } == [
      "wool"
      "silk"
      "linen"
      "linen"
    ]
    && faults.loom.read { } == [ "warp/indigo: frayed" ]
    && faults."warp/indigo".fired
    && faults."warp/ecru".source == "warp"
    && faults."warp/ecru".read { } == [ "warp-wide" ]
    && refused (
      (genGraph.orderedContributions (acc // { nodes = acc.nodes ++ [ "weft" ]; }) "threads").weft.read
        { }
    )
  );
}
