# `an-alias-that-loses-an-aspect-is-refused` — a source's `alias` renames its aspects one to one.
# `stitch` renamed onto `welt` would leave one node for two aspects, and `stich` names no aspect of
# the source: each refuses the call, catchably. The control swaps the two names, which are both
# taken, and each capability follows its aspect. Without the check the first two answer.
{
  asserts,
  genLink,
  mkSelvageRegistry,
  selvageFacets,
}:
let
  hem = mkSelvageRegistry [
    {
      config.aspects = {
        stitch.selvageCap.provides = [ "warp" ];
        welt.selvageCap.provides = [ "weft" ];
      };
    }
  ];
  provided =
    alias:
    builtins.mapAttrs (_: n: genLink.providesOf selvageFacets n.node)
      (genLink.link { } [
        {
          registry = hem.config.aspects;
          keySemantics = selvageFacets;
          origin = [ "hem" ];
          inherit alias;
        }
      ]).nodes;
  refuses = alias: !(builtins.tryEval (builtins.deepSeq (provided alias) null)).success;
in
{
  construct = [ "federated-packaged-subgraph" ];
  check = asserts (
    refuses { stitch = "welt"; }
    && refuses { stich = "gusset"; }
    &&
      provided {
        stitch = "welt";
        welt = "stitch";
      } == {
        "hem/stitch" = [ "weft" ];
        "hem/welt" = [ "warp" ];
      }
  );
}
