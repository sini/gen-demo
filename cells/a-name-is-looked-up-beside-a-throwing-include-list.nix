# `a-name-is-looked-up-beside-a-throwing-include-list` — a registry where one aspect's include list
# throws still answers which node a name is, and what the registry holds under it, for every other
# aspect: the walk that finds the nodes never opens an include list, which holds no nested aspect. The
# aspect named `includes` keeps its nested aspect, so what is skipped is the key and not the name. The
# control: the throwing list does refuse where its own include sites are read.
{
  asserts,
  genAspects,
  genMerge,
}:
let
  cnf.keySemantics.nixos.category = "class";
  registry =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        config.aspects = {
          selvage.weft.nixos = { };
          includes.warp.nixos = { };
          ruche.includes = throw "gen-demo: another aspect's include list was opened";
        };
      }
    ]).config.aspects;
  facts = genAspects.projectionFacts cnf registry;
  answers = v: (builtins.tryEval (builtins.deepSeq v true)).success;
  looked = {
    ids = map (k: facts.nodeIdOf.${k}) [
      "selvage/weft"
      "includes/warp"
    ];
    entry = facts.registry."selvage/weft".name;
    keys = builtins.attrNames facts.registry;
  };
in
{
  construct = [ "a-name-is-looked-up-beside-a-throwing-include-list" ];
  check = asserts (
    answers looked
    &&
      looked == {
        ids = [
          "selvage/weft"
          "includes/warp"
        ];
        entry = "weft";
        keys = [
          "includes"
          "includes/warp"
          "ruche"
          "selvage"
          "selvage/weft"
        ];
      }
    && !(answers facts.includeSitesOf.ruche)
  );
}
