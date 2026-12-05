# shellcheck shell=bash
# ── row 164 -- `link`'s option passed by its renamed name `wire` is refused BY NAME, catchably
#    (den-hoag-7gp66 P3 L6, row 19, rule F; no alias under den-hoag-ufv7b R1 arm A) ──
# gen-link's `link { edges ? {}; } sources` was `link { wire ? {}; } sources`. A field is carried
# nowhere once renamed, so the old name meets the closed options door like any unknown option: it
# is refused when `link opts` is formed, naming the door, the field and the accepted set. The
# unplanted arm is the same federation (row 7's mill and loom) with the filling under `edges`,
# and asserts the resolved value, so a door that refused everything cannot pass it.
row_link_option_passed_by_its_renamed_name_wire='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genLink = gen.lib.aspects.link;
  genAspects = gen.lib.aspects.aspects;
  genMerge = gen.lib.modules.merge;
  facetOpt = genMerge.mkOption { type = genMerge.types.raw; default = null; };
  selvageFacets = { selvageCap = { category = "facet"; contract = "capability"; option = facetOpt; };
                     selvageReq = { category = "facet"; contract = "capability"; option = facetOpt; }; };
  mkReg = modules: let schema = genAspects.mkAspectSchema { keySemantics = selvageFacets; }; in
    genMerge.evalModuleTree { } ([ { options.schema = schema.schemaOption; } (schema.mkAspectModule { }) ] ++ modules);
  mill = mkReg [ { config.aspects.stitch.selvageCap = { provides = [ "warp" "weft" ]; }; } ];
  loom = mkReg [ { config.aspects.braid = { selvageReq = { requires = [ "warp" ]; }; includes = [ (genAspects.keyRef "mill/stitch") ]; }; } ];
  sources = [ { registry = mill.config.aspects; keySemantics = selvageFacets; origin = [ "mill" ]; }
              { registry = loom.config.aspects; keySemantics = selvageFacets; origin = [ "loom" ]; } ];
  filling = { "loom/braid".selvageReq = "mill/stitch"; };
  green = builtins.toJSON (genLink.link { edges = filling; } sources).resolved;
  red = builtins.toJSON (genLink.link { wire = filling; } sources).resolved;
  caught = if (builtins.tryEval (builtins.seq (genLink.link { wire = filling; }) null)).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 link-option-passed-by-its-renamed-name-wire unplanted (the filling under edges links the federation)" \
  "${row_link_option_passed_by_its_renamed_name_wire/BODY/green}" 0 "" "$tmpdir/link-option-passed-by-its-renamed-name-wire-green.err" '{"loom/braid":["warp","weft"]}'
check "T5 link-option-passed-by-its-renamed-name-wire planted   (the same filling under the renamed wire is refused by name)" \
  "${row_link_option_passed_by_its_renamed_name_wire/BODY/red}" 1 \
  "gen-link.link: 'wire' is not an option of this door; the options are closed (accepted: 'edges') (in prelude.checkOptions)" \
  "$tmpdir/link-option-passed-by-its-renamed-name-wire-red.err"
check "T5 link-option-passed-by-its-renamed-name-wire catchable  (the refusal is caught by tryEval at the options application, not an abort)" \
  "${row_link_option_passed_by_its_renamed_name_wire/BODY/caught}" 0 "" "$tmpdir/link-option-passed-by-its-renamed-name-wire-catch.err" 'CAUGHT'
