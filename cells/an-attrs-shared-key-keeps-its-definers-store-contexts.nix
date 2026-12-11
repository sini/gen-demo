# `an-attrs-shared-key-keeps-its-definers-store-contexts` (ADR-0034). Two modules define the same key of a gen
# `types.attrs` option with `==`-equal strings (both "x"), each built from its own `toFile` path. The key is an
# agreeing collapse, and the string served there carries BOTH definers' store contexts: 2 paths.
#
# Red where the per-key fold serves one definer's string (1 context). Live control: nixpkgs' `lib.evalModules` over
# nixpkgs' `types.attrs` on the same twins keeps one context, 1, which is the quotient rule's violation.
{
  asserts,
  genMerge,
  lib,
}:
let
  twin = name: builtins.substring 0 0 (builtins.toFile name name) + "x";
  defs = [
    { config.x.k = twin "36ov9-warp"; }
    { config.x.k = twin "36ov9-weft"; }
  ];
  contexts = s: builtins.length (builtins.attrNames (builtins.getContext s));
  gen =
    (genMerge.evalModuleTree { } (
      [ { options.x = genMerge.mkOption { type = genMerge.types.attrs; }; } ] ++ defs
    )).config.x.k;
  np =
    (lib.evalModules {
      modules = [ { options.x = lib.mkOption { type = lib.types.attrs; }; } ] ++ defs;
    }).config.x.k;
in
{
  construct = [ "an-attrs-shared-key-keeps-its-definers-store-contexts" ];
  check = asserts (gen == "x" && contexts gen == 2 && np == "x" && contexts np == 1);
}
