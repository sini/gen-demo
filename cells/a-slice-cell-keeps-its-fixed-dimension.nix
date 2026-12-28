# `a-slice-cell-keeps-its-fixed-dimension` — gen-select's product adapter over a gen-product slice.
# `cloth` crosses two looms with two weaves, and the slice fixes the loom `jacquard`. Handed the slice
# itself, the adapter knows each cell's loom too: both cells match `jacquard`, none matches its
# negation or the loom `dobby`, and the free dimension still tells `twill` from `satin`. Controls: the
# whole product gives two cells of four for each question, and the wiring by hand, which joins the
# fixed coordinates to the free ones itself, answers as the slice does. Red with an adapter that takes
# no product: the wiring its text gave, `product.coordsOf` alone, leaves the fixed loom out, so every
# cell of the slice failed `jacquard` and matched its negation.
{
  asserts,
  genMerge,
  genProduct,
  genSchema,
  genSelect,
}:
let
  schema = genSchema.evalSchema { } [
    {
      config.schema.loom.options.width = genMerge.mkOption { type = genMerge.types.int; };
      config.schema.weave.options.shafts = genMerge.mkOption { type = genMerge.types.int; };
    }
  ];
  entry = name: {
    inherit name;
    id_hash = name;
  };
  looms = {
    jacquard = entry "jacquard";
    dobby = entry "dobby";
  };
  weaves = {
    twill = entry "twill";
    satin = entry "satin";
  };
  factor = dim: register: {
    inherit dim;
    graph = {
      nodes = builtins.attrNames register;
      edges = _: [ ];
      parent = _: null;
      nodeData = id: register.${id};
    };
  };
  cloth = genProduct.productN "cartesian" [
    (factor "loom" looms)
    (factor "weave" weaves)
  ];
  onJacquard = genProduct.slice { loom = looms.jacquard; } cloth;
  inherit (genSelect.adapters.product) coord mkContext;
  # How many cells match each of: the loom, its negation, the other loom, one weave.
  tally =
    context: graph:
    map
      (
        selector:
        builtins.length (builtins.filter (cell: genSelect.matches selector cell context) graph.nodes)
      )
      [
        (coord "loom" schema.loom looms.jacquard)
        (genSelect.not (coord "loom" schema.loom looms.jacquard))
        (coord "loom" schema.loom looms.dobby)
        (coord "weave" schema.weave weaves.twill)
      ];
  handed = graph: tally (mkContext { product = graph; }) graph;
  byHand =
    graph:
    tally (mkContext {
      nodeIds = graph.nodes;
      coordsFor = cell: graph.product.base // graph.product.coordsOf cell;
    }) graph;
  ofTheSlice = [
    2
    0
    0
    1
  ];
in
{
  construct = [ "a-slice-cell-keeps-its-fixed-dimension" ];
  check = asserts (
    byHand onJacquard == ofTheSlice
    &&
      byHand cloth == [
        2
        2
        2
        2
      ]
    && handed onJacquard == ofTheSlice
    && handed cloth == byHand cloth
  );
}
