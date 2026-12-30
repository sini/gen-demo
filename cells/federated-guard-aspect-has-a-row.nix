# `federated-guard-aspect-has-a-row` — a-guard-aspect-the-link-leaves-out-has-a-manifest-row.
# An aspect that is itself a guard is not a node of a federation: nothing decides its condition. Here
# `overlock` is a guard whose body declares a hole, and `topstitch` is defined twice, plainly with a
# hole and behind a guard. The link serves the rest, wires nothing into either, and its manifest has
# one row for each, saying with `mixed` that `topstitch` also has a definition no condition governs.
# Without the row a reader could not tell that either aspect, or its hole, had been left out.
{
  asserts,
  genAspects,
  genLink,
  mkSelvageRegistry,
  selvageFacets,
}:
let
  pewter = genAspects.guard (genAspects.pred.eq [ "thimble" "name" ] "pewter");
  seam = mkSelvageRegistry [
    {
      config.aspects = {
        warpbeam.selvageCap.provides = [ "warp" ];
        overlock = pewter { selvageCap.requires = [ "warp" ]; };
        topstitch.selvageCap.requires = [ "warp" ];
      };
    }
    { config.aspects.topstitch = pewter { }; }
  ];
  federated = genLink.link { } [
    {
      registry = seam.config.aspects;
      keySemantics = selvageFacets;
      origin = [ "seam" ];
    }
  ];
  row = mixed: from: {
    kind = "guardAspect";
    inherit from mixed;
    fromKind = "aspect";
  };
in
{
  construct = [ "a-guard-aspect-the-link-leaves-out-has-a-manifest-row" ];
  check = asserts (
    federated.manifest == [
      (row false "seam/overlock")
      (row true "seam/topstitch")
    ]
    && builtins.attrNames federated.nodes == [ "seam/warpbeam" ]
    # The control: the same hole written plainly refuses the link.
    && !(builtins.tryEval (
      builtins.deepSeq
        (genLink.link { } [
          {
            registry =
              (mkSelvageRegistry [ { config.aspects.overlock.selvageCap.requires = [ "warp" ]; } ])
              .config.aspects;
            keySemantics = selvageFacets;
            origin = [ "seam" ];
          }
        ]).manifest
        null
    )).success
  );
}
