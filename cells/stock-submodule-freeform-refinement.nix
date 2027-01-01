{
  asserts,
  genMerge,
  lib,
}:
let
  t = lib.types;
  stripes = genMerge.types.int // {
    verify = n: if n > 4 then "at most four stripes" else null;
  };
  sample =
    n:
    (genMerge.evalModuleTree { } [
      {
        options.cloth = genMerge.mkOption {
          type = t.submodule {
            freeformType = t.lazyAttrsOf stripes;
            options.width = lib.mkOption {
              type = t.int;
              default = 12;
            };
          };
        };
      }
      { cloth.stripes = n; }
    ]).config.cloth;
  rejected = sample 7;
in
{
  construct = [ "stock-submodule-freeform-refinement" ];
  check = asserts (
    builtins.attrNames rejected == [
      "stripes"
      "width"
    ]
    && rejected.width == 12
    && !(builtins.tryEval rejected.stripes).success
    && (sample 2).stripes == 2
  );
}
