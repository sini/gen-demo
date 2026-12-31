# A saved reference loads the member it was saved from, or it is refused. A field whose reference a hook
# answers says so in its kind; it stays out of the file, and the hook is asked again.
{
  asserts,
  genMerge,
  genSchema,
}:
let
  types = genMerge.types;
  field = type: genMerge.mkOption { inherit type; };
  schema = genSchema.evalSchema { } [
    {
      # a lamp is identified by its name alone, a kiln by its name and its room
      config.schema.lamp = { };
      config.schema.kiln.options.room = field types.str;
      config.schema.studio.options = {
        lamp = field (genSchema.declarationOf "lamp");
        kiln = field (genSchema.declarationOf "kiln");
        # "any" is no lamp's name, so a hook answers here
        spare = field (genSchema.declarationOf "lamp") // {
          coerce = true;
        };
      };
    }
  ];
  # Several identifying fields are saved by the caller's own choice, field by field.
  codec = genSchema.mkCodec {
    fields.kiln = {
      encode = kiln: {
        __reference = 1;
        kind = "kiln";
        fields = { inherit (kiln) name room; };
      };
    };
    # the file would hold the hook's answer, and not what to ask it
    excludeFields = [ "spare" ];
  } schema.studio;
  workshop =
    studio: kilns:
    (genMerge.evalModuleTree { } [
      (
        { config, ... }:
        {
          options.lamps = genSchema.mkInstanceRegistry { } schema.lamp;
          options.kilns = genSchema.mkInstanceRegistry { } schema.kiln;
          options.studios = genSchema.mkInstanceRegistry {
            refs.lamp = config.lamps;
            refs.kiln = config.kilns;
            refs.spare = {
              instances = config.lamps;
              coerce = default: name: if name == "any" then config.lamps.birch else default;
            };
          } schema.studio;
          config.lamps.amber = { };
          config.lamps.birch = { };
          config.kilns = kilns;
          config.studios.north = studio;
        }
      )
    ]).config.studios.north;
  saved = codec.json.serialize (
    workshop {
      lamp = "amber";
      kiln = "brick";
      spare = "any";
    } { brick.room = "shed"; }
  );
  # Lamps that stand in for each other: the registry binds itself, and its refinement asks for the reference while a
  # lamp is being checked. A saved one loads there too, and a second lamp of the same name is still a refusal.
  spares =
    more:
    (genMerge.evalModuleTree { } [
      (
        { config, ... }:
        let
          kinds = genSchema.evalSchema { } [
            {
              config.schema.lamp.options.spare = genMerge.mkOption {
                type = genSchema.refined (types.nullOr (genSchema.declarationOf "lamp")) {
                  check = lamp: lamp == null || lamp.name != "candle";
                  message = "a candle is no spare";
                };
                default = null;
              };
            }
          ];
        in
        {
          options.lamps = genSchema.mkInstanceRegistry { refs.spare = config.lamps; } kinds.lamp;
          config.lamps = {
            amber.spare = {
              __reference = 1;
              kind = "lamp";
              fields.name = "birch";
            };
            birch = { };
          }
          // more;
        }
      )
    ]).config.lamps.amber.spare.name;
  load = workshop (codec.json.deserialize saved // { spare = "any"; });
  refused = v: !(builtins.tryEval (builtins.deepSeq v v)).success;
in
{
  construct = [ "a-saved-reference-loads-its-member-or-refuses" ];
  check = asserts (
    (load { brick.room = "shed"; }).kiln.room == "shed"
    && (load { brick.room = "shed"; }).lamp.name == "amber"
    && (load { brick.room = "shed"; }).spare.name == "birch"
    # left in, the codec refuses the kind before it reads anything
    && refused (genSchema.mkCodec { } schema.studio)
    && refused (load { brick.room = "loft"; }).kiln.name
    && spares { } == "birch"
    && refused (spares {
      store.name = "birch";
    })
    && refused (codec.json.deserialize ''{"lamp":"amber"}'').lamp
  );
}
