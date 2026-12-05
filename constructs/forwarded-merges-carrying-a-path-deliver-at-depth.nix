# ── forwarded-merges-carrying-a-path-deliver-at-depth (ADR-0032 ruling 2, ADR-0025 item 1; gen-delivery `forward`) ──
# Invented nodes over the REAL `genDelivery.forward` and `genDelivery.realize`: a merge at every level through two
# distinct relay cells, `l<i>` -> `x<i>`, `y<i>` -> `l<i+1>`, 64 levels deep. Each cell owns one spool,
# `spools.<cell>`, in class `c`. The relay routes `x<i>`, `y<i>` sit at the root; the MERGE routes `a<i>`, `b<i>`
# carry a path, `importsAt [ "sub" ]`, which the receiver declares: `sub` is the receiver itself, one level down.
# So the deepest target `l64` reads its own spool at the top and, `k` levels down under `sub`, the spools of
# `l<64-k>`, `x<64-k>` and `y<64-k>`. A target whose merges carry a path is neither tree-shaped nor flat-placed, so
# its read takes `forward`'s path-context walk, linear in depth; before it, the read re-materialised the received
# set per route per level, quadratic in depth.
{ genDelivery, lib }:
let
  inherit (lib) mkOption types;
  d = 64;
  ln = i: "l${toString i}";
  levels = builtins.genList (i: i) d;
  route =
    {
      name,
      node,
      order ? [ 0 ],
      path ? [ ],
    }:
    {
      inherit name order;
      producer = node;
      site = "gen-demo:${node}/${name}";
      from = {
        class = "c";
        inherit node;
        select = "cell";
      };
      recipe.importsAt = path;
    };
  # The receiver, recursive at `sub`: each level declares its spools and, at `sub`, the level below it.
  levelModule = {
    options.spools = mkOption {
      type = types.attrsOf (
        types.submoduleWith {
          shorthandOnlyDefinesConfig = true;
          modules = [
            {
              options.thread = mkOption {
                type = types.lines;
                default = "";
              };
            }
          ];
        }
      );
      default = { };
    };
    options.sub = mkOption {
      type = types.submoduleWith {
        shorthandOnlyDefinesConfig = true;
        modules = [ levelModule ];
      };
      default = { };
    };
  };
  terminals.c = { modules, ... }: (lib.evalModules { modules = [ levelModule ] ++ modules; }).config;
  cells =
    map ln (levels ++ [ d ])
    ++ lib.concatMap (i: [
      "x${toString i}"
      "y${toString i}"
    ]) levels;
  projected = {
    nodes = lib.genAttrs cells (n: {
      bindings.node.name = n;
      classes.c = [ { spools.${n}.thread = n; } ];
    });
    occurrenceIds = lib.genAttrs cells (_: {
      c = [ "own" ];
    });
  };
  routes = builtins.listToAttrs (
    lib.concatMap (
      i:
      let
        si = toString i;
      in
      [
        {
          name = "x${si}";
          value = [
            (route {
              name = "x${si}";
              node = ln i;
            })
          ];
        }
        {
          name = "y${si}";
          value = [
            (route {
              name = "y${si}";
              node = ln i;
            })
          ];
        }
        {
          name = ln (i + 1);
          value = [
            (route {
              name = "a${si}";
              node = "x${si}";
              path = [ "sub" ];
            })
            (route {
              name = "b${si}";
              node = "y${si}";
              order = [ 1 ];
              path = [ "sub" ];
            })
          ];
        }
      ]
    ) levels
  );
in
{
  mergesCarryingAPath = {
    inherit d;
    # The deepest target's receiver value, one level per merge under `sub`.
    read =
      (genDelivery.realize { } terminals
        (genDelivery.forward { routes.c = routes; } terminals projected).projected
      ).c.${ln d};
  };
}
