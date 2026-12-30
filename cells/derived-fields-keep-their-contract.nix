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
      }
    ]).spool;
  read =
    ply:
    (genMerge.evalModuleTree { } [
      {
        options.spools = genSchema.mkInstanceRegistry { derive = _: { blue = { inherit ply; }; }; } kind;
        config.spools.blue = { };
      }
    ]).config.spools.blue.ply;
in
{
  construct = [ "derived-fields-keep-their-contract" ];
  check = asserts (
    read 4 == 4 && !(builtins.tryEval (read (-1))).success && !(builtins.tryEval (read "four")).success
  );
}
