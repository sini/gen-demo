# shellcheck shell=bash
# ── a projection leaves the dead-nested lint to inspection, under `abort-on-warn` ──
# gen-delivery's `project` reads `projectionFacts`, which never runs gen-aspects' registry-wide
# dead-nested lint, so a description-only nested aspect no node reaches costs a projection no warning:
# under `abort-on-warn` the unplanted arm must evaluate and its stdout is the projected node's class
# module count, 1. The planted arm asks for the lint explicitly: `graphFacts` over the same registry
# must abort naming the dead node, so the clean projection is a skipped lint, not a registry with
# nothing to warn about. The arms run as processes with the setting (`nixopts`).
row_a_projection_leaves_the_dead_nested_lint_to_inspection='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genAspects = gen.lib.aspects.aspects;
  genDelivery = gen.lib.framework.delivery;
  merge = gen.lib.modules.merge;
  cnf = {
    nodeKinds = [ "spindle" ];
    keySemantics.nixos.category = "class";
    moduleArgs = { config = true; lib = true; };
  };
  config = (merge.evalModuleTree { } [
    { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
    {
      options.spindles = merge.mkOption { type = merge.types.attrsOf merge.types.raw; default = { }; };
      config.spindles.bodkin.aspects = [ "selvage" ];
    }
    { config.aspects = { selvage.nixos = { }; ruche.deep.description = "a placeholder"; }; }
  ]).config;
  projected = toString (builtins.length (genDelivery.project { selectNodes = v: v.spindles; } cnf config).nodes.bodkin.classes.nixos);
  inspected = toString (builtins.length (genAspects.graphFacts cnf config.aspects).deadNested);
in BODY'
nixopts=(--option abort-on-warn true)
check "T5 a-projection-leaves-the-dead-nested-lint-to-inspection unplanted (project over an unlisted description-only nested aspect evaluates under abort-on-warn)" \
  "${row_a_projection_leaves_the_dead_nested_lint_to_inspection/BODY/projected}" 0 "" "$tmpdir/a-projection-leaves-the-dead-nested-lint-to-inspection-green.err" '1'
check "T5 a-projection-leaves-the-dead-nested-lint-to-inspection planted   (explicit graphFacts over the same registry aborts, naming it)" \
  "${row_a_projection_leaves_the_dead_nested_lint_to_inspection/BODY/inspected}" 1 \
  "gen-aspects: nested aspect(s) \`ruche/deep\` deliver nothing" \
  "$tmpdir/a-projection-leaves-the-dead-nested-lint-to-inspection-red.err"
nixopts=()
