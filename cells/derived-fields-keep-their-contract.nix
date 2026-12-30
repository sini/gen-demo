{
  asserts,
  genSchema,
  genMerge,
}:
let
  kind =
    (genSchema.evalSchema { } [
      {
        config.schema.spool.options.ply = genMerge.mkOption {
          type = genSchema.refined genMerge.types.int genSchema.refinements.positive;
          default = 2;
        };
        config.schema.spool.options.dye = genMerge.mkOption {
          type = genMerge.types.str;
          default = "indigo";
          apply = color: { inherit color; };
        };
        config.schema.spool.options.weave = genMerge.mkOption {
          default = { };
          type = genMerge.types.submodule {
            options.label = genMerge.mkOption {
              type = genMerge.types.str;
              default = "twill";
              apply = label: label + "!";
            };
          };
        };
      }
    ]).spool;
  read =
    ply:
    (genMerge.evalModuleTree { } [
      {
        options.spools = genSchema.mkInstanceRegistry {
          derive = xs: {
            blue = xs.blue // {
              inherit ply;
            };
          };
        } kind;
        config.spools.blue = { };
      }
    ]).config.spools.blue;
in
{
  construct = [ "derived-fields-keep-their-contract" ];
  check = asserts (
    (read 4).ply == 4
    && (read 4).dye.color == "indigo"
    && (read 4).weave.label == "twill!"
    && !(builtins.tryEval (read (-1)).ply).success
    && !(builtins.tryEval (read "four").ply).success
  );
}
