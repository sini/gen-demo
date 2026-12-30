{ genMerge, lib }:
let
  t = genMerge.types;
  sub = t.submodule {
    options.x = genMerge.mkOption { type = t.int; };
    options.addresses = genMerge.mkOption {
      type = t.listOf t.anything;
      default = [ ];
    };
  };
  recording = t.defineType (
    sub
    // {
      nests = sub.nests // {
        declAt = true;
        entry = d: {
          imports = [ (sub.nests.entry { inherit (d) file value; }) ];
          config.addresses = [ d.declAt ];
        };
      };
    }
  );
  read =
    type: value:
    (genMerge.evalModuleTree { } [
      {
        options.service = genMerge.mkOption { inherit type; };
        config.service = value;
      }
    ]).config.service;
in
{
  foreignChildren = {
    native = (read (t.attrsOf recording) { web.x = 7; }).web;
    coerced = read (lib.types.coercedTo lib.types.int (x: { inherit x; }) recording) 7;
    unique = read (lib.types.uniq recording) { x = 7; };
    called = read (lib.types.functionTo sub) (x: { inherit x; }) 7;
  };
}
