# shellcheck shell=bash
# ── a class module that names an argument nobody supplies is refused BY NAME where it reads it: the
#    argument, the class key, the aspect and the node ──
# `chalk` is declared an argument (`nodeKinds.chalk = false`). The module is delivered either way; the planted
# arm reads the option that takes the chalk, the unplanted arm the one that does not, so a library that
# refused the whole module cannot pass it, and one that dropped the module leaves neither option.
row_a_class_module_missing_an_argument_refuses_where_it_reads_it='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genRules = gen.lib.framework.rules;
  genAspects = gen.lib.aspects.aspects;
  genMerge = gen.lib.modules.merge;
  genDelivery = gen.lib.framework.delivery;
  faille = gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: "faille");
  cnf = {
    nodeKinds = { thimble = true; chalk = false; };
    keySemantics.couching.category = "class";
    moduleArgs.config = true;
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  declared = builtins.attrNames cnf.nodeKinds;
  values = (genMerge.evalModuleTree { } [
    ((genAspects.mkAspectSchema cnf).mkAspectModule { })
    { options.lambdas = genRules.lambdas; }
    (genRules.defunctionalize { inherit cnf declared; key = "row_a_class_module_missing_an_argument_refuses_where_it_reads_it"; lambdasPath = [ "lambdas" ]; aspectPaths = [ [ "aspects" ] ]; } {
      aspects.hem.couching = { chalk, config, ... }: { stitch = "hem"; hue = chalk; };
    })
  ]).config;
  cnfR = cnf // { ref = genRules.mkApply { inherit (values) lambdas; inherit cnf declared; }; };
  node = (genDelivery.project {
    selectNodes = _: { faille.aspects = [ "hem" ]; };
    instances = genAspects.instancesFor cnfR values.aspects
      { suppliers.${faille}.thimble = "faille"; containment = { }; cuts = { }; }
      { faille = { members = [ "hem" ]; sources.thimble = faille; }; };
  } cnfR values).nodes.faille;
  couched = (genMerge.evalModuleTree { } ([ { freeformType = genMerge.types.lazyAttrsOf genMerge.types.anything; } ] ++ node.classes.couching or [ ])).config;
  caught = if (builtins.tryEval couched.hue).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 a-class-module-missing-an-argument-refuses-where-it-reads-it unplanted (the option that does not read the chalk is served)" \
  "${row_a_class_module_missing_an_argument_refuses_where_it_reads_it/BODY/couched.stitch}" 0 "" "$tmpdir/a-class-module-missing-an-argument-refuses-where-it-reads-it-green.err" 'hem'
check "T5 a-class-module-missing-an-argument-refuses-where-it-reads-it planted   (the option that reads the chalk is refused by name)" \
  "${row_a_class_module_missing_an_argument_refuses_where_it_reads_it/BODY/couched.hue}" 1 \
  "takes \`chalk\`, which nothing supplies there" "$tmpdir/a-class-module-missing-an-argument-refuses-where-it-reads-it-red.err"
check "T5 a-class-module-missing-an-argument-refuses-where-it-reads-it catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_a_class_module_missing_an_argument_refuses_where_it_reads_it/BODY/caught}" 0 "" "$tmpdir/a-class-module-missing-an-argument-refuses-where-it-reads-it-catch.err" 'CAUGHT'
