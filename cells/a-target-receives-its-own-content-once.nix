# `a-target-receives-its-own-content-once` — through the REAL `genDelivery.forward` and
# `genDelivery.realize`. `spool` takes what `bolt` declares, and `bolt` takes `spool`'s whole cell,
# which brings `bolt`'s own content back; `gathered` gives `bolt` a subtree route rooted at itself.
# Either way `bolt`'s own item stands once at its own level. Controls: without a route back the item
# stands once; `spool`, a relay, still carries it; and a second occurrence with the same content is
# another delivery, so both arrive. Red while the returned item was delivered a second time.
{
  asserts,
  genDelivery,
  lib,
}:
let
  terminals.weft =
    { modules, ... }:
    builtins.sort builtins.lessThan
      (lib.evalModules {
        modules = [
          {
            options.threads = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
            };
          }
        ]
        ++ modules;
      }).config.threads;
  # Two nodes, one item each: `<node>` holds the occurrence `own-<node>` with the thread given.
  projectedOf = threads: {
    nodes = builtins.mapAttrs (name: thread: {
      bindings.node = { inherit name; };
      classes.weft = [ { threads = [ thread ]; } ];
    }) threads;
    occurrenceIds = builtins.mapAttrs (name: _: { weft = [ "own-${name}" ]; }) threads;
    containment.warp = {
      parent = null;
      marked = false;
    };
    innermost = {
      bolt = [ ];
      spool = [ "warp" ];
    };
  };
  route = name: from: {
    inherit name;
    producer = "loom";
    site = "gen-demo:own-content/${name}";
    order = [ 0 ];
    from = {
      class = "weft";
    }
    // from;
    recipe.importsAt = [ ];
  };
  out = route "out" {
    node = "bolt";
    select = "declared";
  };
  back = route "back" {
    node = "spool";
    select = "cell";
  };
  gather = route "gather" {
    subtree = "bolt";
    select = "declared";
  };
  realized =
    threads: routes:
    (genDelivery.realize { } terminals
      (genDelivery.forward { routes.weft = routes; } terminals (projectedOf threads)).projected
    ).weft;
  differing = {
    bolt = "linen";
    spool = "wool";
  };
  alike = {
    bolt = "linen";
    spool = "linen";
  };
  roundTrip = {
    spool = [ out ];
    bolt = [ back ];
  };
  both = [
    "linen"
    "wool"
  ];
in
{
  construct = [ "a-target-receives-its-own-content-once" ];
  check = asserts (
    realized differing roundTrip == {
      bolt = both;
      spool = both;
    }
    && (realized differing { bolt = [ gather ]; }).bolt == both
    &&
      (realized alike roundTrip).bolt == [
        "linen"
        "linen"
      ]
    && (realized differing { spool = [ out ]; }).bolt == [ "linen" ]
  );
}
