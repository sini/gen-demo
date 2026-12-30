{
  asserts,
  genMerge,
  lib,
}:
let
  verify = x: if x.dye == "indigo" then null else "choose indigo";
  cloth = genMerge.types.defineType ((lib.types.attrsOf lib.types.anything) // { inherit verify; });
  sample =
    dye:
    genMerge.evalModuleTree { } [
      {
        freeformType = cloth;
        options.width = genMerge.mkOption {
          type = lib.types.int;
          default = 5;
        };
      }
      {
        inherit dye;
        thread = "silk";
      }
    ];
  bad = sample "ochre";
  mixed =
    (genMerge.evalModuleTree { } [
      { options.loom = genMerge.mkOption { type = lib.types.nullOr (lib.types.submodule { }); }; }
      { loom = null; }
      { loom = { }; }
    ]).config.loom;
in
{
  construct = [ "one-verdict" ];
  check = asserts (
    (builtins.attrNames bad.config) == [
      "dye"
      "thread"
      "width"
    ]
    && bad.config.width == 5
    && !(builtins.tryEval bad.config.thread).success
    && (sample "indigo").config.thread == "silk"
    && !(builtins.tryEval mixed).success
  );
}
