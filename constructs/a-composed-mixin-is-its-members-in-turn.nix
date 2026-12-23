# ── A COMPOSED MIXIN IS ITS MEMBERS APPLIED IN TURN ──
# A `service` kind whose base already declares `cipher` and `tags`, with three mixins: one builds
# `metricsPort` from the `port` the base declares, one builds `metricsUrl` from the `metricsPort` the
# first left, and one, in the Beta direction, offers a `cipher` the base's own must beat. The schema
# takes them once as a list and once as one composition, itself holding a composition. A fourth mixin,
# limited to `service`, is served there and refused on a `user` kind, inside a composition as alone.
{
  genAlgebra,
  genMerge,
  inputs,
}:
let
  inherit (genAlgebra) record;
  cmtSchema = inputs.gen.lib.substrate.schema;
  inherit (cmtSchema) mkMixin composeMixins beta;
  opt =
    type: default:
    genMerge.mkOption {
      type = genMerge.types.${type};
      inherit default;
    };
  cmtMetrics =
    mkMixin
      {
        requires = [ "port" ];
        provides = [ "metricsPort" ];
      }
      (parent: {
        metricsPort = opt "int" ((record.select "port" parent).default + 1000);
        tags = [ "metrics" ];
      });
  cmtUrl = mkMixin { requires = [ "metricsPort" ]; } (parent: {
    metricsUrl = opt "str" "http://localhost:${toString (record.select "metricsPort" parent).default}";
  });
  cmtCipher = beta (
    mkMixin { } (_: {
      cipher = opt "str" "offered";
    })
  );
  cmtServiceOnly = mkMixin { kinds = [ "service" ]; } (_: {
    unit = opt "str" "svc";
  });
  cmtKind =
    kindName: mixins:
    (genMerge.evalModuleTree { } [
      {
        options.schema = cmtSchema.mkSchemaOption {
          collections.tags.default = [ ];
          baseModule = {
            port = opt "int" 8080;
            cipher = opt "str" "own";
            tags = [ "base" ];
          };
          inherit mixins;
        };
      }
      { config.schema.${kindName} = { }; }
    ]).config.schema.${kindName};
  cmtOf =
    mixins:
    let
      kind = cmtKind "service" mixins;
      instance = (genMerge.evalModuleTree { } [ kind ]).config;
    in
    {
      inherit (kind) tags;
      inherit (instance) metricsUrl cipher;
    };
  cmtServed =
    kindName: mixins:
    let
      names = builtins.attrNames (cmtKind kindName mixins).options;
    in
    (builtins.tryEval (builtins.deepSeq names (builtins.elem "unit" names))).value;
in
{
  cmtRead = {
    listed = cmtOf [
      cmtMetrics
      cmtUrl
      cmtCipher
    ];
    composed = cmtOf [
      (composeMixins [
        (composeMixins [
          cmtMetrics
          cmtUrl
        ])
        cmtCipher
      ])
    ];
    limited = {
      service = cmtServed "service" [ (composeMixins [ cmtServiceOnly ]) ];
      user = cmtServed "user" [ (composeMixins [ cmtServiceOnly ]) ];
      userAlone = cmtServed "user" [ cmtServiceOnly ];
    };
  };
}
