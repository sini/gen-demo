# ── What a module function returns is a module. Each form is the aspect `pocket`, written as a module
# function beside a plain definition, and is read twice: through gen-rules' loader, and with the same
# modules handed to gen-merge without it. `require` and `imports` bring a module beside settings, and a
# closure in the list of a required module is registered and fires. `mkBefore` round a whole configuration
# orders no list, and `mkForce` round one would rank a list that nobody wrote; both are refused.
{
  genRules,
  genAspects,
  genMerge,
  inputs,
}:
let
  D = [ "thimble" ];
  cnf = {
    nodeKinds = D;
    keySemantics.nixos.category = "class";
    moduleArgs.config = true;
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  load =
    i:
    genRules.defunctionalize {
      inherit cnf;
      declared = D;
      key = "gen-demo:module-function-result:${toString i}";
      lambdasPath = [ "lambdas" ];
      aspectPaths = [ [ "aspects" ] ];
    };
  marks = name: { nixos.marks = [ name ]; };
  treeOf =
    loaded: result:
    let
      modules = [
        { aspects.pocket = marks "plain"; }
        { aspects.pocket = { config, ... }: result; }
      ];
    in
    (genMerge.evalModuleTree { } (
      [
        { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
        { options.lambdas = genRules.lambdas; }
      ]
      ++ (
        if loaded then
          [
            (load 0 (builtins.elemAt modules 0))
            (load 1 (builtins.elemAt modules 1))
          ]
        else
          modules
      )
    )).config;
  marksOf =
    parts:
    builtins.sort builtins.lessThan
      (genMerge.evalModuleTree { } (
        [
          {
            options.marks = genMerge.mkOption {
              type = genMerge.types.listOf genMerge.types.str;
              default = [ ];
            };
          }
        ]
        ++ parts
      )).config.marks;
  own = loaded: result: marksOf [ (treeOf loaded result).aspects.pocket.nixos ];
  both = result: {
    loaded = own true result;
    without = own false result;
  };
  # the whole aspect read, its list too
  serves =
    result:
    let
      inherit ((treeOf true result).aspects) pocket;
    in
    (builtins.tryEval (
      builtins.deepSeq [
        (marksOf [ pocket.nixos ])
        pocket.includes
      ] null
    )).success;
  required = marks "required";

  closureTree = treeOf true {
    require = [ { includes = [ ({ thimble, ... }: marks "fired-${thimble}") ]; } ];
  };
  vocab = genAspects.mkGuardVocab (
    cnf
    // {
      ref = genRules.mkApply {
        inherit (closureTree) lambdas;
        inherit cnf;
        declared = D;
      };
    }
  );
  inherit (inputs.gen.lib.substrate.identity) hashIdentity;
  fired = map (vocab.applyGuardWith {
    context.thimble = "pewter";
    sources.thimble = hashIdentity "entity" [ "name" ] (_: "pewter");
    scope = { };
  }) closureTree.aspects.pocket.includes;
in
{
  moduleFunctionResult = {
    require = both ({ require = [ required ]; } // marks "own");
    imports = both ({ imports = [ required ]; } // marks "own");
  };
  moduleFunctionResultFired = marksOf (map (e: e.nixos) fired);
  moduleFunctionResultOrdered = serves (genMerge.mkIf true (genMerge.mkBefore (marks "own")));
  moduleFunctionResultOverridden = serves (genMerge.mkForce (marks "own"));
}
