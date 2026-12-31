# `a-changed-copy-of-a-kind-is-refused-by-the-selector`. A selector on a kind asks what kind each
# node has. A node whose kind value is `bobbin // { … }` keeps `bobbin`'s mark while being another
# value, so `sel.kind bobbin`, `sel.not` over it and `sel.subkind bobbin` refuse it, as `kindEq`
# does, and so does the set form `sel.matching` beside an honest node. The honest kind and
# `bobbin // { }` are selected. Red when the copy is selected or counted as another kind, or when an
# honest node is refused.
{
  asserts,
  genMerge,
  genSelect,
  inputs,
}:
let
  schema = inputs.gen.lib.substrate.schema;
  str = genMerge.mkOption { type = genMerge.types.str; };
  kinds =
    (genMerge.evalModuleTree { } [
      { options.schema = schema.mkSchemaOption { }; }
      {
        config.schema.bobbin.options.thread = str;
        config.schema.thimble.options.size = str;
      }
    ]).config.schema;
  inherit (kinds) bobbin thimble;
  copy = bobbin // {
    description = "a copy";
  };
  ctx =
    kindOf: ids:
    genSelect.adapters.registry.mkContext {
      nodes = ids;
      data = _: { };
      parent = _: null;
      kindFor = kindOf;
      entryFor = id: { id_hash = id; };
    };
  one = v: ctx (_: v) [ "reel" ];
  pair = ctx (id: if id == "spool" then bobbin else copy) [
    "spool"
    "reel"
  ];
  selected = s: v: genSelect.matches s "reel" (one v);
  refused = v: !(builtins.tryEval (builtins.deepSeq v v)).success;
in
{
  construct = [ "a-selector-on-a-kind-refuses-a-changed-copy" ];
  check = asserts (
    selected (genSelect.kind bobbin) bobbin
    && selected (genSelect.kind bobbin) (bobbin // { })
    && selected (genSelect.subkind bobbin) bobbin
    && !(selected (genSelect.kind bobbin) thimble)
    && refused (selected (genSelect.kind bobbin) copy)
    && refused (selected (genSelect.not (genSelect.kind bobbin)) copy)
    && refused (selected (genSelect.subkind bobbin) copy)
    && refused (
      genSelect.matching (genSelect.kind bobbin) pair [
        "spool"
        "reel"
      ]
    )
  );
}
