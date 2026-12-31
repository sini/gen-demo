# Two modules define a list between them. A refinement on the list judges what they make together, once, so an
# empty part, or a part that is too short alone, is no refusal; what they make together still can be.
{
  asserts,
  genMerge,
  genSchema,
}:
let
  types = genMerge.types;
  pairOf =
    type:
    genSchema.refined type {
      check = v: builtins.length (if builtins.isList v then v else builtins.attrNames v) == 2;
      message = "a crew is two";
    };
  # `crew' over two or more modules; `lamp' is a reference that the registry binds
  crew =
    type: parts:
    (genMerge.evalModuleTree { } (
      [
        (
          { config, ... }:
          let
            schema = genSchema.evalSchema { } [
              {
                config.schema.lamp = { };
                config.schema.studio.options.crew = genMerge.mkOption { type = pairOf type; };
              }
            ];
          in
          {
            options.lamps = genSchema.mkInstanceRegistry { } schema.lamp;
            options.studios = genSchema.mkInstanceRegistry { refs.crew = config.lamps; } schema.studio;
            config.lamps.amber = { };
            config.lamps.birch = { };
          }
        )
      ]
      ++ map (part: { config.studios.north.crew = part; }) parts
    )).config.studios.north.crew;
  lamp = genSchema.declarationOf "lamp";
  names = v: map (l: l.name) v;
  refused = v: !(builtins.tryEval (builtins.deepSeq v v)).success;
  both = [
    "amber"
    "birch"
  ];
in
{
  construct = [ "a-refinement-judges-a-list-and-not-its-parts" ];
  check = asserts (
    names (
      crew (types.listOf lamp) [
        [ ]
        both
      ]
    ) == both
    &&
      names (
        crew (types.listOf lamp) [
          [ "amber" ]
          [ "birch" ]
        ]
      ) == both
    &&
      builtins.attrNames (
        crew (types.attrsOf lamp) [
          { }
          {
            left = "amber";
            right = "birch";
          }
        ]
      ) == [
        "left"
        "right"
      ]
    && refused (
      crew (types.listOf lamp) [
        both
        [ "amber" ]
      ]
    )
    && refused (
      crew (types.attrsOf lamp) [
        { }
        { left = "amber"; }
      ]
    )
  );
}
