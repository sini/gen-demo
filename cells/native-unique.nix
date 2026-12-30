{ genMerge, asserts }:
let
  t = genMerge.types;
  sub = t.submodule { options.width = genMerge.mkOption { type = t.int; }; };
  loom =
    (genMerge.evalModuleTree { } [
      {
        options.loom = genMerge.mkOption {
          type = t.unique { message = "Choose one weave."; } (t.attrsOf sub);
        };
        config.loom.blue.width = 4;
      }
    ]).config.loom;
  spool = t.submodule { options.seeds = genMerge.mkOption { type = t.listOf t.anything; }; };
  recording = t.defineType (
    spool
    // {
      nests = spool.nests // {
        declAt = true;
        entry = d: {
          imports = [ (spool.nests.entry { inherit (d) file value; }) ];
          config.seeds = [ d.declAt ];
        };
      };
    }
  );
  seeds =
    type:
    (genMerge.evalModuleTree { } [
      { options.spools = genMerge.mkOption { inherit type; }; }
      { config.spools.blue = { }; }
    ]).config.spools.blue.seeds;
  control = seeds (t.attrsOf recording);
in
{
  construct = [ "native-unique" ];
  check = asserts (
    loom.blue.width == 4
    &&
      control == [
        [
          "a:1"
          "spools"
          "blue"
        ]
      ]
    && seeds (t.attrsOf (t.uniq recording)) == control
    && seeds (t.uniq (t.attrsOf recording)) == control
  );
}
