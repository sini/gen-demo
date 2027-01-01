{
  asserts,
  genMerge,
  genAspects,
  genLink,
}:
let
  registry =
    providerPrefix: aspects:
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema { }).mkAspectOption { inherit providerPrefix; }; }
      { inherit aspects; }
    ]).config.aspects;
  source = name: aspects: {
    origin = [ name ];
    registry = aspects;
    keySemantics = { };
  };
  linen = registry [ "linen" ] { pattern.description = "linen pattern"; };
  target =
    pattern:
    let
      wool = registry [ "wool" ] {
        pattern.description = "wool pattern";
        panel.includes = [ pattern ];
      };
      linked = genLink.link { } [
        (source "wool" wool)
        (source "linen" linen)
      ];
    in
    map (edge: edge.to) linked.graph.edges;
in
{
  construct = [ "a-foreign-pattern-keeps-its-origin" ];
  check = asserts (
    target linen.pattern == [ "linen/pattern" ]
    && target (genAspects.keyRef "linen/pattern") == [ "linen/pattern" ]
    && target "pattern" == [ "wool/pattern" ]
  );
}
