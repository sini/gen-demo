# shellcheck shell=bash
# ── an-alias-that-loses-an-aspect-is-refused-by-name -- a source's `alias` that would give two
#    aspects one name, or that names no aspect of the source, names both sides of the mistake ──
row_an_alias_that_loses_an_aspect_is_refused_by_name='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genLink = gen.lib.aspects.link;
  genAspects = gen.lib.aspects.aspects;
  genMerge = gen.lib.modules.merge;
  facetOpt = genMerge.mkOption { type = genMerge.types.raw; default = null; };
  selvageFacets = { selvageCap = { category = "facet"; contract = "capability"; option = facetOpt; }; };
  schema = genAspects.mkAspectSchema { keySemantics = selvageFacets; };
  hem = genMerge.evalModuleTree { } [
    { options.schema = schema.schemaOption; }
    (schema.mkAspectModule { })
    { config.aspects = { stitch.selvageCap.provides = [ "warp" ]; welt.selvageCap.provides = [ "weft" ]; }; }
  ];
  linked = genLink.link { } [ { registry = hem.config.aspects; keySemantics = selvageFacets; origin = [ "hem" ]; alias = ALIAS; } ];
in builtins.toJSON (builtins.mapAttrs (_: n: n.node.selvageCap.provides) linked.nodes)'
check "T5 an-alias-that-loses-an-aspect-is-refused-by-name unplanted (a swap of two taken names links)" \
  "${row_an_alias_that_loses_an_aspect_is_refused_by_name/ALIAS/'{ stitch = "welt"; welt = "stitch"; }'}" 0 "" \
  "$tmpdir/an-alias-that-loses-an-aspect-is-refused-by-name-green.err" '{"hem/stitch":["weft"],"hem/welt":["warp"]}'
check "T5 an-alias-that-loses-an-aspect-is-refused-by-name planted   (an aspect renamed onto a taken name)" \
  "${row_an_alias_that_loses_an_aspect_is_refused_by_name/ALIAS/'{ stitch = "welt"; }'}" 1 \
  "gen-link.link: in the source at origin 'hem', aspects 'stitch', 'welt' would all be named 'hem/welt'" \
  "$tmpdir/an-alias-that-loses-an-aspect-is-refused-by-name-red.err"
check "T5 an-alias-that-loses-an-aspect-is-refused-by-name planted   (an alias key the source does not define)" \
  "${row_an_alias_that_loses_an_aspect_is_refused_by_name/ALIAS/'{ stich = "gusset"; }'}" 1 \
  "gen-link.link: in the source at origin 'hem', 'alias' names 'stich', which this source does not define (it defines: 'stitch', 'welt')" \
  "$tmpdir/an-alias-that-loses-an-aspect-is-refused-by-name-unknown-red.err"
