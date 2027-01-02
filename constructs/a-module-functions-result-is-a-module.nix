# ── What a module function returns is a module. Each form is the aspect `pocket`, written as a module
# function beside a plain definition, and is read twice: through gen-rules' loader, and with the same
# modules handed to gen-merge without it. `require` and `imports` bring a module beside settings. A
# context function in such a module is refused, since what its body says can't be judged before it fires;
# it is written as a definition of its own. `mkBefore` round a whole configuration orders no list, and
# `mkForce` round one would rank a list that nobody wrote; both are refused.
{
  genRules,
  genAspects,
  genDelivery,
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

  # What a thimble gets of `pocket`, its definitions read through the loader and delivered by gen-delivery.
  # `null` where the delivery refuses.
  deliveredOf =
    definitions:
    let
      values =
        (genMerge.evalModuleTree { } (
          [
            { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
            { options.lambdas = genRules.lambdas; }
          ]
          ++ builtins.genList (i: load i { aspects.pocket = builtins.elemAt definitions i; }) (
            builtins.length definitions
          )
        )).config;
      cnfR = cnf // {
        ref = genRules.mkApply {
          inherit (values) lambdas;
          inherit cnf;
          declared = D;
        };
      };
      pewter = inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: "pewter");
      instances =
        genAspects.instancesFor cnfR values.aspects
          {
            suppliers.${pewter}.thimble = "pewter";
            containment = { };
            cuts = { };
          }
          {
            pewter = {
              members = [ "pocket" ];
              sources.thimble = pewter;
            };
          };
      got = marksOf (
        (genDelivery.project {
          selectNodes = _: { pewter.aspects = [ "pocket" ]; };
          inherit instances;
        } cnfR values).nodes.pewter.classes.nixos or [ ]
      );
      read = builtins.tryEval (builtins.deepSeq got got);
    in
    if read.success then read.value else null;
  whereThimble = genAspects.guard (genAspects.pred.has "thimble");
  # A guard in the list, beside a guard of the aspect itself.
  listed =
    body:
    let
      list.includes = [ (whereThimble body) ];
      beside =
        definition:
        deliveredOf [
          (whereThimble (marks "guard"))
          definition
        ];
    in
    {
      brought = beside ({ config, ... }: { imports = [ list ]; } // marks "own");
      function = beside ({ config, ... }: marks "own" // list);
      plain = beside (marks "own" // list);
    };
in
{
  moduleFunctionResult = {
    require = both ({ require = [ required ]; } // marks "own");
    imports = both ({ imports = [ required ]; } // marks "own");
  };
  # a context function in the list of a module that stands beside settings
  moduleFunctionResultContext = serves (
    {
      require = [ { includes = [ ({ thimble, ... }: marks "fired-${thimble}") ]; } ];
    }
    // marks "own"
  );
  moduleFunctionResultOrdered = serves (genMerge.mkIf true (genMerge.mkBefore (marks "own")));
  # OPEN, as it is today: gen-delivery refuses such a guard in a plain set whatever its body says, and serves it
  # in what a module function returns, `imports` or none, a body with a typo too.
  moduleFunctionResultListedGuard = {
    right = listed (marks "listed");
    typo = listed { stray = [ "listed" ]; };
  };
  moduleFunctionResultOverridden = serves (genMerge.mkForce (marks "own"));
}
