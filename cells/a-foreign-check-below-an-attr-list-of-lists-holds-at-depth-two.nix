# `a-foreign-check-below-an-attr-list-of-lists-holds-at-depth-two` (ADR-0039). A nixpkgs `addCheck` over a gen
# `submodule`, two nixpkgs containers down (`attrListOf (listOf …)`), keeps its check: a selvage the check accepts
# is served, and one it rejects is refused catchably. Red if the check is dropped below the first container, which
# serves the rejected selvage.

{
  asserts,
  genMerge,
  lib,
}:

let
  t = genMerge.types;
  selvage = t.submodule {
    options.weave = genMerge.mkOption {
      type = t.str;
      default = "plain";
    };
  };
  notTwill = v: v.weave != "twill";
  looms =
    weave:
    (genMerge.evalModuleTree { } [
      {
        _file = "looms.nix";
        options.looms = genMerge.mkOption {
          type = lib.types.attrListOf (lib.types.listOf (lib.types.addCheck selvage notTwill));
        };
      }
      {
        _file = "warp.nix";
        config.looms = [ { east = [ { inherit weave; } ]; } ];
      }
    ]).config.looms;
  served = looms "satin";
  rejected = builtins.tryEval (builtins.deepSeq (looms "twill") true);
in
{
  construct = [ "a-foreign-check-below-an-attr-list-of-lists-holds-at-depth-two" ];
  check = asserts (served == [ { east = [ { weave = "satin"; } ]; } ] && !rejected.success);
}
