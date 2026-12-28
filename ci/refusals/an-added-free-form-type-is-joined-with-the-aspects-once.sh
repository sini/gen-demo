# shellcheck shell=bash
# ── an added free-form type that clashes is refused naming each statement once ──
# A framework that adds modules to every aspect (`aspectModules`) has the aspect's free-form type stated by
# one module, the payload module, where both the keyed core and the payload module stated it before and
# the two were joined again for every aspect. An added module whose `freeformType` does not merge with the
# nested-aspect slot is refused as before, and the refusal's "defined in" list now names the aspect's own
# statement once beside the added module's file; before, it named an unknown file twice. The unplanted arm
# is an added module declaring an option, served on the aspect.
row_an_added_free_form_type_is_joined_with_the_aspects_once='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genAspects = gen.lib.aspects.aspects;
  genMerge = gen.lib.modules.merge;
  t = genMerge.types;
  aspectsWith = mods: (genMerge.evalModuleTree { } [
    { options.aspects = (genAspects.mkAspectSchema { aspectModules = mods; }).mkAspectOption { }; }
    { aspects.dup.sleeve = { description = "cuff"; }; }
  ]).config.aspects;
  green = (aspectsWith [ { _file = "welt.nix"; options.gusset = genMerge.mkOption { type = t.str; default = "felted"; }; } ]).dup.gusset;
  planted = builtins.deepSeq (aspectsWith [ { _file = "welt.nix"; freeformType = t.lazyAttrsOf t.int; } ]).dup.sleeve "SERVED";
  caught = if (builtins.tryEval planted).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 an-added-free-form-type-is-joined-with-the-aspects-once unplanted (an added option is served on the aspect)" \
  "${row_an_added_free_form_type_is_joined_with_the_aspects_once/BODY/green}" 0 "" \
  "$tmpdir/an-added-free-form-type-is-joined-with-the-aspects-once-green.err" 'felted'
check "T5 an-added-free-form-type-is-joined-with-the-aspects-once planted   (a clashing added free-form type is refused, each statement named once)" \
  "${row_an_added_free_form_type_is_joined_with_the_aspects_once/BODY/planted}" 1 \
  "whose element types do not merge: \`aspect' at the freeform slot of \`dup\` and \`int' at a declared position, which the first type's own \`functor' does not reconcile); defined in <unknown-file>, welt.nix" \
  "$tmpdir/an-added-free-form-type-is-joined-with-the-aspects-once-red.err"
check "T5 an-added-free-form-type-is-joined-with-the-aspects-once catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_an_added_free_form_type_is_joined_with_the_aspects_once/BODY/caught}" 0 "" \
  "$tmpdir/an-added-free-form-type-is-joined-with-the-aspects-once-catch.err" 'CAUGHT'
