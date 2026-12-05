# shellcheck shell=bash
# ── a forwarded occurrence reaching one target at two paths is refused BY NAME (ADR-0025 item 1, ADR-0032 ruling 2) ──
# The shape `forwarded-merges-carrying-a-path-deliver-at-depth` reads, cut to one merge: `s` owns the occurrence
# `os`, relayed s -> m at the root and m -> x, m -> y at the root; `t` takes x at [ "sub" ] and y at a second path.
# The planted arm puts y at [ "other" ], so `os` arrives at `t` at two paths and the read must end in `forward`'s own
# refusal text, catchably. The unplanted arm puts y at [ "sub" ] too and reads `os` delivered once under `sub`, so a
# `forward` that refused every merge carrying a path cannot pass it. The receiver declares both paths, so a walk that
# merged the two arrivals would deliver rather than fail on an undeclared option.
row_a_forwarded_occurrence_at_two_paths_is_refused_by_name='let
  inputs = (builtins.getFlake (toString ./.)).inputs;
  genDelivery = inputs.gen.lib.framework.delivery;
  lib = inputs.nixpkgs.lib;
  route = name: node: order: path: {
    inherit name order;
    producer = node;
    site = "gen-demo:${node}/${name}";
    from = { class = "c"; inherit node; select = "cell"; };
    recipe.importsAt = path;
  };
  spools = lib.mkOption {
    type = lib.types.attrsOf (lib.types.submoduleWith {
      shorthandOnlyDefinesConfig = true;
      modules = [ { options.thread = lib.mkOption { type = lib.types.lines; default = ""; }; } ];
    });
    default = { };
  };
  below = lib.mkOption {
    type = lib.types.submoduleWith { shorthandOnlyDefinesConfig = true; modules = [ { options.spools = spools; } ]; };
    default = { };
  };
  recv = { options.spools = spools; options.sub = below; options.other = below; };
  terminals.c = { modules, ... }: (lib.evalModules { modules = [ recv ] ++ modules; }).config;
  projected = {
    nodes = lib.genAttrs [ "s" "m" "x" "y" "t" ] (n: {
      bindings.node.name = n;
      classes.c = if n == "s" then [ { spools.s.thread = "s"; } ] else [ ];
    });
    occurrenceIds = lib.genAttrs [ "s" "m" "x" "y" "t" ] (n: { c = if n == "s" then [ "os" ] else [ ]; });
  };
  at = py: (genDelivery.realize { } terminals (genDelivery.forward {
    routes.c = {
      m = [ (route "ms" "s" [ 0 ] [ ]) ];
      x = [ (route "xm" "m" [ 0 ] [ ]) ];
      y = [ (route "ym" "m" [ 0 ] [ ]) ];
      t = [ (route "a" "x" [ 0 ] [ "sub" ]) (route "b" "y" [ 1 ] py) ];
    };
  } terminals projected).projected).c.t;
  green = let v = at [ "sub" ]; in builtins.concatStringsSep "," (builtins.attrNames v.sub.spools ++ builtins.attrNames v.other.spools);
  planted = at [ "other" ];
  caught = if (builtins.tryEval (builtins.deepSeq planted true)).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 a-forwarded-occurrence-at-two-paths-is-refused-by-name unplanted (both relays at [ \"sub\" ]: os delivered once)" \
  "${row_a_forwarded_occurrence_at_two_paths_is_refused_by_name/BODY/green}" 0 "" \
  "$tmpdir/a-forwarded-occurrence-at-two-paths-is-refused-by-name-green.err" 's'
check "T5 a-forwarded-occurrence-at-two-paths-is-refused-by-name planted   (the relays at [ \"sub\" ] and [ \"other\" ]: refused by name)" \
  "${row_a_forwarded_occurrence_at_two_paths_is_refused_by_name/BODY/planted}" 1 \
  "gen-delivery: forward: occurrence [\"s\",\"c\",\"os\"] arrives at target c.t at 2 paths (sub, other; routes x/a, y/b)" \
  "$tmpdir/a-forwarded-occurrence-at-two-paths-is-refused-by-name-red.err"
check "T5 a-forwarded-occurrence-at-two-paths-is-refused-by-name catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_a_forwarded_occurrence_at_two_paths_is_refused_by_name/BODY/caught}" 0 "" \
  "$tmpdir/a-forwarded-occurrence-at-two-paths-is-refused-by-name-catch.err" 'CAUGHT'
