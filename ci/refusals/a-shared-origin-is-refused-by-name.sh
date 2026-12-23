# shellcheck shell=bash
# ── a-shared-origin-is-refused-by-name -- two sources at one origin, and an external source that
#    takes the importer's name, are each refused naming the position and the origin ──
row_a_shared_origin_is_refused_by_name='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genLink = gen.lib.aspects.link;
  genAspects = gen.lib.aspects.aspects;
  genMerge = gen.lib.modules.merge;
  facetOpt = genMerge.mkOption { type = genMerge.types.raw; default = null; };
  selvageFacets = { selvageCap = { category = "facet"; contract = "capability"; option = facetOpt; }; };
  mkReg = modules: let schema = genAspects.mkAspectSchema { keySemantics = selvageFacets; }; in
    genMerge.evalModuleTree { } ([ { options.schema = schema.schemaOption; } (schema.mkAspectModule { }) ] ++ modules);
  mill = mkReg [ { config.aspects.stitch.selvageCap.provides = [ "warp" ]; } ];
  part = n: { imports = [ { key = "selvedge"; config.aspects.selvedge.selvageCap.provides = [ "warp" ]; } ]; config.aspects.${n}.includes = [ "selvedge" ]; };
  merged = mkReg [ (part "hem") (part "cuff") ];
  src = origin: reg: { registry = reg.config.aspects; keySemantics = selvageFacets; inherit origin; };
in builtins.toJSON (builtins.attrNames (genLink.link { } SOURCES).nodes)'
check "T5 a-shared-origin-is-refused-by-name unplanted (contributors merged into one registry link)" \
  "${row_a_shared_origin_is_refused_by_name/SOURCES/'[ (src [ "bolt" ] merged) ]'}" 0 "" \
  "$tmpdir/a-shared-origin-is-refused-by-name-green.err" '["bolt/cuff","bolt/hem","bolt/selvedge"]'
check "T5 a-shared-origin-is-refused-by-name planted   (one source listed twice at one origin)" \
  "${row_a_shared_origin_is_refused_by_name/SOURCES/'[ (src [ "mill" ] mill) (src [ "mill" ] mill) ]'}" 1 \
  "gen-link.link: sources 1, 2 share origin 'mill'." \
  "$tmpdir/a-shared-origin-is-refused-by-name-red.err"
check "T5 a-shared-origin-is-refused-by-name planted   (a source filed under the importer's name)" \
  "${row_a_shared_origin_is_refused_by_name/SOURCES/'[ (src [ "self" ] mill) ]'}" 1 \
  'gen-link.link: origin [ "self" ] on source 1.' \
  "$tmpdir/a-shared-origin-is-refused-by-name-self-red.err"
