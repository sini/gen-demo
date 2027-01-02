{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
  genRules,
  inputs,
}:
let
  mark = text: { weave.marks = [ text ]; };
  declared = [ "loom" ];
  cnf = {
    nodeKinds = declared;
    keySemantics.weave.category = "class";
    moduleArgs = {
      config = true;
      lib = true;
      options = true;
    };
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  id = inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: "loom");
  clothFrom = clothLess { };
  # `cuts`: what the loom leaves out
  clothLess =
    cuts: pattern: list:
    let
      values =
        (genMerge.evalModuleTree { } [
          ((genAspects.mkAspectSchema cnf).mkAspectModule { })
          { options.lambdas = genRules.lambdas; }
          (genRules.defunctionalize
            {
              inherit cnf declared;
              key = "gen-demo:an-edited-pattern-keeps-its-own-thread";
              lambdasPath = [ "lambdas" ];
              aspectPaths = [ [ "aspects" ] ];
            }
            (
              { config, ... }:
              {
                aspects = {
                  inherit pattern;
                  trim = mark "silk";
                  work.includes = list config.aspects;
                };
              }
            )
          )
        ]).config;
      firing = cnf // {
        ref = genRules.mkApply {
          inherit cnf declared;
          inherit (values) lambdas;
        };
      };
      instances =
        genAspects.instancesFor firing values.aspects
          {
            suppliers.${id}.loom = "loom";
            containment.loom = {
              parent = null;
              key = "loom";
              identity = id;
              marked = false;
              bindings = { };
            };
            inherit cuts;
          }
          {
            loom = {
              members = [ "work" ];
              sources.loom = id;
            };
          };
      graph = genDelivery.project {
        inherit instances;
        selectNodes = _: { loom.aspects = [ "work" ]; };
      } firing values;
      finish =
        { modules, ... }:
        builtins.sort builtins.lessThan
          (genMerge.evalModuleTree { } (
            [
              { options.marks = genMerge.mkOption { type = genMerge.types.listOf genMerge.types.str; }; }
            ]
            ++ modules
          )).config.marks;
    in
    (genDelivery.realize { } { weave = finish; } graph).weave.loom;
  cloth = clothFrom (mark "linen");
  # the thread is the loom's own
  dyed = clothFrom {
    weave = { loom, ... }: { marks = [ "dyed on ${loom}" ]; };
  };
  trimmed = a: a.pattern // { includes = [ a.trim ]; };
  refuses = result: !(builtins.tryEval (builtins.deepSeq result true)).success;
in
{
  construct = [ "an-edited-pattern-keeps-its-own-thread" ];
  check = asserts (
    cloth (a: [ (a.pattern // mark "wool") ]) == [ "wool" ]
    &&
      cloth (a: [ (trimmed a) ]) == [
        "linen"
        "silk"
      ]
    && refuses (
      cloth (a: [
        a.pattern
        (trimmed a)
      ])
    )
    && refuses (
      cloth (a: [
        (trimmed a)
        a.pattern
      ])
    )
    &&
      cloth (a: [
        a.pattern
        a.pattern
      ]) == [ "linen" ]
    && dyed (a: [ a.pattern ]) == [ "dyed on loom" ]
    &&
      dyed (a: [ (a.pattern // { includes = a.pattern.includes ++ [ a.trim ]; }) ]) == [
        "dyed on loom"
        "silk"
      ]
    # a loom that leaves the trim out still weaves the edited pattern
    &&
      clothLess { loom = [ "trim" ]; } (mark "linen") (a: [
        (a.pattern // mark "wool")
        a.trim
      ]) == [ "wool" ]
    && refuses (dyed (a: [ (a.pattern // mark "wool") ]))
    && refuses (dyed (a: [ (trimmed a) ]))
  );
}
