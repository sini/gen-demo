{
  asserts,
  genAspects,
  genMerge,
}:
let
  numbers = genMerge.mkOption {
    type = genMerge.types.defineType {
      name = "numbers";
      check = x: builtins.isInt x || builtins.isFloat x;
      mergeDefs = _: defs: map (d: builtins.typeOf d.value) defs;
    };
  };
  keySemantics.values = {
    category = "channel";
    option = numbers;
  };
  guards = genAspects.mkGuardVocab { inherit keySemantics; };
  schema = genAspects.mkAspectSchema { inherit keySemantics; };
  definitions = [
    1
    1.0
  ];
  place =
    wrap:
    (genMerge.evalModuleTree { } (
      [
        { options.schema = schema.schemaOption; }
        (schema.mkAspectModule { })
      ]
      ++ map (value: { config.aspects.sample = wrap { values = value; }; }) definitions
    )).config.aspects.sample;
  fired = guards.applyGuard { } (place guards.vocab.always);
  typed =
    (genMerge.evalModuleTree { } [
      { options.values = numbers; }
      { config.values = fired.values; }
    ]).config.values;
  ordinary =
    (genMerge.evalModuleTree { } (
      [
        { options.values = genMerge.mkOption { type = genMerge.types.anything; }; }
      ]
      ++ map (value: { config.values.nested = value; }) definitions
    )).config.values.nested;
in
{
  construct = [ "guard-carrier-merges-by-the-module-law" ];
  check = asserts (
    typed == [
      "int"
      "float"
    ]
    && typed == (place (x: x)).values
    && !(builtins.tryEval ordinary).success
  );
}
