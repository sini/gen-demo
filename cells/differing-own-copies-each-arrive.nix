# `differing-own-copies-each-arrive` — differing-own-copies-each-arrive, den-hoag-3i3et Part C. `==`
# is not transitive past 2^53, so `skein`'s float makes `bolt`'s two differing integers one class, one
# id. `bolt` compares its own copies of that id with each other: neither equals the other, so both
# arrive, the later under `{ id; copy = 1; }`. LIVE CONTROL, same run: `bolt` with `skein` absent
# receives the same two values under two ids. Red where delivery compares through the class (Part A):
# `bolt` receives one value beside `skein`.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
}:
let
  cnf.keySemantics.couching.category = "class";
  t = genMerge.types;
  twill = x: {
    name = "twill";
    couching.counts = [ x ];
  };
  project =
    hosts: aspects:
    let
      values =
        (genMerge.evalModuleTree { } [
          ((genAspects.mkAspectSchema cnf).mkAspectModule { })
          {
            options.hosts = genMerge.mkOption {
              type = t.attrsOf t.raw;
              default = { };
            };
          }
          {
            inherit aspects;
            hosts = builtins.mapAttrs (_: m: { aspects = m; }) hosts;
          }
        ]).config;
    in
    genDelivery.project {
      selectNodes = _: values.hosts;
    } cnf values;
  bolt = {
    includes = [
      (twill 9007199254740993)
      (twill 9007199254740992)
    ];
  };
  beside =
    project
      {
        bolt = [ "bolt" ];
        skein = [ "skein" ];
      }
      {
        inherit bolt;
        skein.includes = [ (twill 9007199254740992.0) ];
      };
  alone = project { bolt = [ "bolt" ]; } { inherit bolt; };
  # a class key's content is a deferred module: its counts are read through each `imports` layer
  countsIn =
    m:
    if builtins.isAttrs m then
      map builtins.toJSON (m.counts or [ ]) ++ builtins.concatMap countsIn (m.imports or [ ])
    else
      [ ];
  counts =
    p: h: builtins.sort builtins.lessThan (builtins.concatMap countsIn p.nodes.${h}.classes.couching);
  ids = p: h: p.nodes.${h}.elementIds.couching;
  both = [
    "9007199254740992"
    "9007199254740993"
  ];
  # Total over the red arm: every read below answers rather than aborts.
  at = l: i: if builtins.length l > i then builtins.elemAt l i else "<none>";
  later = at (ids beside "bolt") 1;
in
{
  construct = [ "differing-own-copies-each-arrive" ];
  check = asserts (
    counts beside "bolt" == both
    && counts alone "bolt" == both
    &&
      map builtins.typeOf (ids beside "bolt") == [
        "string"
        "set"
      ]
    &&
      map builtins.typeOf (ids alone "bolt") == [
        "string"
        "string"
      ]
    && builtins.isAttrs later
    && later.copy == 1
    && later.id == at (ids beside "bolt") 0
    && builtins.length (ids beside "skein") == 1
  );
}
