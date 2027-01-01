# A deferred reference is looked up in the registry that holds it, so it points back to its own kind. One to another
# kind is refused by name; the direct binding serves it.
{
  asserts,
  genMerge,
  genSchema,
}:
let
  inherit (genSchema) declarationOf evalSchema mkInstanceRegistry;
  inherit (genMerge) evalModuleTree mkOption types;
  schema = evalSchema { } [
    {
      config.schema.lamp = { };
      config.schema.studio.options = {
        lamp = mkOption { type = declarationOf "lamp"; };
        peer = mkOption {
          type = types.nullOr (declarationOf "studio");
          default = null;
        };
      };
    }
  ];
  at =
    deferred:
    (evalModuleTree { } [
      ({ config, ... }: {
        options.lamps = mkInstanceRegistry { } schema.lamp;
        options.studios = mkInstanceRegistry {
          refs.lamp =
            if deferred then
              {
                instances = config.lamps;
                deferred = true;
              }
            else
              config.lamps;
          refs.peer = {
            instances = config.studios;
            deferred = true;
          };
        } schema.studio;
        config.lamps.amber = { };
        config.studios.amber = {
          lamp = "amber";
          peer = "blue";
        };
        config.studios.blue.lamp = "amber";
      })
    ]).config.studios.amber;
in
{
  construct = [ "a-deferred-reference-points-back-to-its-own-kind" ];
  check = asserts (
    (at false).lamp.name == "amber"
    && (at false).peer.name == "blue"
    && !(builtins.tryEval (at true).lamp.name).success
  );
}
