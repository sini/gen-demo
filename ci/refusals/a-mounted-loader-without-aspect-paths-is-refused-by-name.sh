# shellcheck shell=bash
# ── a-mounted-loader-without-aspect-paths-is-refused-by-name -- a framework that mounts gen-rules'
#    registration table but hands the loader no `aspectPaths` is refused at the loader, naming the
#    missing setting and the call it belongs in ──
# Without `aspectPaths` the loader lowers no aspect position, so a closure written at one reached
# gen-aspects unlowered and was refused there as a bare context closure, never naming the setting.
# The planted arm omits `aspectPaths` and nothing else; the unplanted arm is the same framework and
# the same module with `aspectPaths` given, whose closure is lowered to a door node that fires, so a
# loader that refused every mounted call cannot pass it.
row_a_mounted_loader_without_aspect_paths_is_refused_by_name='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genRules = gen.lib.framework.rules;
  genAspects = gen.lib.aspects.aspects;
  genMerge = gen.lib.modules.merge;
  inherit (gen.lib.substrate.identity) hashIdentity;
  D = [ "thimble" "bobbin" ];
  cnf = {
    nodeKinds = D;
    keySemantics.nixos.category = "class";
    moduleArgs = { config = true; pkgs = true; };
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  schema = genAspects.mkAspectSchema cnf;
  loadWith = extra: genRules.defunctionalize ({ inherit cnf; declared = D; key = "row_a_mounted_loader_without_aspect_paths_is_refused_by_name"; lambdasPath = [ "lambdas" ]; } // extra);
  fn = { thimble, ... }: { description = "hem-${thimble}"; };
  tree = extra:
    (genMerge.evalModuleTree { } [
      { options.aspects = schema.mkAspectOption { }; }
      { options.lambdas = genRules.lambdas; }
      (loadWith extra { aspects.hem.includes = [ fn ]; })
    ]).config;
  given = tree { aspectPaths = [ [ "aspects" ] ]; };
  door = genRules.mkApply { inherit (given) lambdas; inherit cnf; declared = D; };
  vocab = genAspects.mkGuardVocab (cnf // { ref = door; });
  node = builtins.head (builtins.filter (x: builtins.isAttrs x && (x.__guard or false)) given.aspects.hem.includes);
  lowered = (vocab.applyGuardWith { context.thimble = "pewter"; sources.thimble = hashIdentity "entity" [ "name" ] (_: "pewter"); scope = { }; } node).description;
  omitted = builtins.deepSeq (tree { }).aspects.hem "delivered";
in BODY'
check "T5 a-mounted-loader-without-aspect-paths-is-refused-by-name unplanted (given aspectPaths, the closure is lowered and fires)" \
  "${row_a_mounted_loader_without_aspect_paths_is_refused_by_name/BODY/lowered}" 0 "" "$tmpdir/a-mounted-loader-without-aspect-paths-is-refused-by-name-green.err" 'hem-pewter'
check "T5 a-mounted-loader-without-aspect-paths-is-refused-by-name planted   (the mount without aspectPaths is refused by name at the loader)" \
  "${row_a_mounted_loader_without_aspect_paths_is_refused_by_name/BODY/omitted}" 1 \
  'gen-rules.defunctionalize: `cnf.aspectModules` holds a `lambdasMount` and `aspectPaths` is not set' \
  "$tmpdir/a-mounted-loader-without-aspect-paths-is-refused-by-name-red.err"
