# `movement-lands-every-unhidden-route` — C4, path order. What a movement lands is decided by van
# Antwerpen et al. 2018, Fig. 1: an item is hidden only where EVERY route to it is beaten, and a
# route is beaten at the first step where it parts from another, never by its length.
#
# `ranked` puts `gathers` above `tacks`. `hem —gathers→ faille —gathers→ grosgrain` beats both
# `hem —tacks→ grosgrain` and `faille —tacks→ pewter`, so `grosgrain` lands through its two-step
# route and `pewter` does not. Keeping only the shortest route to `grosgrain` before comparing keeps
# the beaten one and lands `pewter`. `tied` ranks nothing: `faille` hides the `grosgrain` behind it,
# and the longer route over `damask` still lands it. Each arm's control removes the second route.
{
  asserts,
  genScope,
  genView,
  bastingRelata,
  identityMark,
}:
let
  alphabet = [
    "gathers"
    "tacks"
  ];
  labels = genView.edgeLabels { letters = alphabet; };
  landed =
    {
      layers,
      gathers ? { },
      tacks ? { },
      declares,
    }:
    let
      admission = genScope.wellFormed {
        inherit alphabet;
        expression = "(gathers|tacks)*";
      };
      order = genScope.labelOrder {
        inherit alphabet layers;
        endOfPath = -1;
      };
    in
    (genView.viewRelation {
      engine = genScope;
      marks = _: [ ];
      orderMark = identityMark labels;
      definition = genView.compositions.movement {
        channel = "selvage";
        relation = "gimp";
        root = "hem";
        direction = "outbound";
        inherit admission order;
        wellFormed = _: true;
        empty = [ ];
        tieSet = genView.tieSets.union;
        combine = genView.combines.listAppend;
        dedup = genView.dedups.none;
      };
      graph = genView.scopeGraph {
        carrier = genView.carrier {
          inherit labels;
          relations = genView.relations { names = [ "gimp" ]; };
          relatumLabels = genView.relatumLabels { names = builtins.attrNames bastingRelata; };
          labelWellFormedness = admission;
          labelOrder = order;
          dataOrder = genView.dataOrder {
            channel = "selvage";
            keyOf = _: "selvage";
          };
        };
        scopes = [
          "hem"
          "faille"
          "damask"
          "grosgrain"
          "pewter"
        ];
        edges = {
          gathers = id: gathers.${id} or [ ];
          tacks = id: tacks.${id} or [ ];
        };
        data = map (scope: {
          inherit scope;
          relation = "gimp";
          datum = [ scope ];
        }) declares;
      };
    }).value;

  # Which items land is the subject; the sequence they are listed in is not.
  lands = args: builtins.sort builtins.lessThan (landed args);

  ranked = {
    layers = [
      [ "gathers" ]
      [ "tacks" ]
    ];
    declares = [
      "grosgrain"
      "pewter"
    ];
    gathers = {
      hem = [ "faille" ];
      faille = [ "grosgrain" ];
    };
    tacks = {
      hem = [ "grosgrain" ];
      faille = [ "pewter" ];
    };
  };
  tied = {
    layers = [ alphabet ];
    declares = [
      "faille"
      "grosgrain"
    ];
    tacks = {
      hem = [
        "faille"
        "damask"
      ];
      faille = [ "grosgrain" ];
      damask = [ "pewter" ];
      pewter = [ "grosgrain" ];
    };
  };
in
{
  construct = [ "movement" ];
  check = asserts (
    lands ranked == [ "grosgrain" ]
    && lands (ranked // { tacks.faille = [ "pewter" ]; }) == [ "grosgrain" ]
    &&
      lands tied == [
        "faille"
        "grosgrain"
      ]
    &&
      lands (
        tied
        // {
          tacks = {
            hem = [ "faille" ];
            faille = [ "grosgrain" ];
          };
        }
      ) == [ "faille" ]
  );
}
