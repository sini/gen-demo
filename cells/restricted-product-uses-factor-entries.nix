# `restricted-product-uses-factor-entries` — C59. The rows of a restriction name members; the factors
# supply their records. A row holding an outdated copy of the sharp needle lists the current one, and
# the predicate reads the current one. A row naming a needle that is gone, and a row with a column
# that is not a dim, are refused by the listing and by the point test, also beside a valid row. A
# slice taken at the outdated needle addresses the member the listing gives. Before, the outdated
# copy was listed with its old gauge, and the needle that was gone was listed as a member.
{
  asserts,
  genProduct,
}:
let
  entry =
    id: fields:
    {
      id_hash = id;
      name = id;
    }
    // fields;
  needles = {
    sharp = entry "sharp" { gauge = 9; };
    betweens = entry "betweens" { gauge = 10; };
  };
  threads = {
    silk = entry "silk" { };
    linen = entry "linen" { };
  };
  factor = dim: register: {
    inherit dim;
    graph = {
      nodes = builtins.attrNames register;
      edges = _: [ ];
      parent = _: null;
      nodeData = id: register.${id} or (throw "the ${dim} register has no ${id}");
    };
  };
  space = genProduct.productN "cartesian" [
    (factor "needle" needles)
    (factor "thread" threads)
  ];
  current = {
    needle = needles.sharp;
    thread = threads.silk;
  };
  outdated = current // {
    needle = entry "sharp" { gauge = 7; };
  };
  gone = current // {
    needle = entry "darner" { gauge = 9; };
  };
  extraColumn = current // {
    thimble = "pewter";
  };
  restricted = membership: genProduct.restrict membership space;
  answers = value: (builtins.tryEval (builtins.deepSeq value true)).success;
  refusedByBoth =
    cells:
    !(answers (
      genProduct.nodeCoordinates (restricted {
        inherit cells;
      })
    ))
    && !(answers (
      genProduct.nodeAt current (restricted {
        inherit cells;
      })
    ));
  isGauge9 = restricted { predicate = c: c.needle.gauge == 9; };
in
{
  construct = [ "restricted-product-and-its-membership-index" ];
  check = asserts (
    genProduct.nodeCoordinates (restricted {
      cells = [ outdated ];
    }) == [ current ]
    &&
      genProduct.nodeCoordinates (restricted {
        cells = [ outdated ];
        predicate = c: c.needle.gauge == 9;
      }) == [ current ]
    && refusedByBoth [
      gone
      current
    ]
    && refusedByBoth [
      extraColumn
      current
    ]
    # The control of the two refusals: the valid row alone is listed and addressed.
    && !(refusedByBoth [ current ])
    && answers (
      genProduct.nodeAt current (restricted {
        cells = [ current ];
      })
    )
    &&
      genProduct.nodeAt { inherit (current) thread; } (genProduct.fiber "needle" outdated.needle isGauge9)
      == genProduct.nodeAt { inherit (current) thread; } (
        genProduct.fiber "needle" current.needle isGauge9
      )
  );
}
