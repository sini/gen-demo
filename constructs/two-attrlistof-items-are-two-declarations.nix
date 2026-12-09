# ── TWO ATTRLISTOF ITEMS ARE TWO DECLARATIONS (gen-merge + gen-aspects, mounted in nixpkgs) ──
# nixpkgs' `lib.evalModules` declares `h` as stock `types.attrListOf` over gen-aspects' aspect submodule, and two
# modules each define one item holding one unnamed include element of aspect `k`. Stock `attrListOf` merges each
# item in its own call over ONE definition, so the export bridge's root anchors both at `a:1`; the root also carries
# the definition's declaration coordinate (the source positions of its value's attributes), so the two elements are
# two declarations. Two function-valued items, which have no position, are the control: one id, and `graphFacts`
# refuses the pair on one host rather than keep one.
{
  genAspects,
  inputs,
  ...
}:
let
  lib = inputs.nixpkgs.lib;
  items =
    ms:
    (lib.evalModules {
      modules = [
        {
          options.h = lib.mkOption {
            type = lib.types.attrListOf (genAspects.aspectSubmodule { });
            default = { };
          };
        }
      ]
      ++ ms;
    }).config.h;
  pq = items [
    { h = [ { k.includes = [ { description = "pin"; } ]; } ]; }
    { h = [ { k.includes = [ { description = "quill"; } ]; } ]; }
  ];
  fun = items [
    { h = [ { k = { ... }: { includes = [ { description = "pin"; } ]; }; } ]; }
    { h = [ { k = { ... }: { includes = [ { description = "quill"; } ]; }; } ]; }
  ];
  inc0 = v: builtins.head v.k.includes;
  oneHost = l: {
    k = (builtins.head l).k // {
      includes = lib.concatMap (v: v.k.includes) l;
    };
  };
  idOf = e: {
    inherit (e) key id_hash description;
  };
in
{
  attrListItemIds = {
    items = map (v: idOf (inc0 v)) pq;
    nodes = builtins.length (genAspects.graphFacts { } (oneHost pq)).nodes;
    funItems = map (v: idOf (inc0 v)) fun;
    funRefused =
      !(builtins.tryEval (builtins.deepSeq (genAspects.graphFacts { } (oneHost fun)).nodes true)).success;
  };
}
