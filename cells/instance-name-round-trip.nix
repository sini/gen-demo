# A registry key and the name chosen for its instance can differ.
{
  asserts,
  genMerge,
  genSchema,
}:
let
  schema = genSchema.evalSchema { } [
    { config.schema.host.options.addr = genMerge.mkOption { type = genMerge.types.str; }; }
  ];
  codec = genSchema.mkCodec { } schema.host;
  load =
    hosts:
    (genMerge.evalModuleTree { } [
      {
        options.hosts = genSchema.mkInstanceRegistry { } schema.host;
        config.hosts = hosts;
      }
    ]).config.hosts;
  before = load {
    warp = {
      name = "indigo";
      addr = "A";
    };
    weft.addr = "B";
  };
  after = load (codec.decodeAll (codec.encodeAll before));
in
{
  construct = [ "a-registry-keeps-an-instances-name-and-id" ];
  check = asserts (
    after.warp.name == "indigo"
    && after.warp.id_hash == before.warp.id_hash
    && after.weft.name == "weft"
    && after.weft.id_hash == before.weft.id_hash
    && after.weft.addr == "B"
  );
}
