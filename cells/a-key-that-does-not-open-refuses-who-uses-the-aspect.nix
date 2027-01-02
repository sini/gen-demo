# `a-key-that-does-not-open-refuses-who-uses-the-aspect` — a misspelt class key of an aspect may be content that was meant
# for a thimble, so each thimble that the aspect reaches is refused, in every way it can reach one, and no other is.
# The control is the same tree with the key spelt as it is declared: everybody is served, and `pewter` receives what the
# refusal spoke of. Red where one broken key stops every thimble, and where a copy brings `selvage` in without a word.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
}:
let
  cnf = {
    nodeKinds = [ "thimble" ];
    keySemantics.couching.category = "class";
  };
  stitch = s: { couching.stitches = [ s ]; };
  bare =
    aspect:
    removeAttrs aspect [
      "id_hash"
      "key"
      "meta"
    ];
  # `key`: how the second class key of `selvage` and of `ruche.deep` is spelt; `pewter` lists `uses`.
  read =
    key: uses: extra:
    let
      second = {
        ${key}.stitches = [ "second" ];
      };
      config =
        (genMerge.evalModuleTree { } (
          [
            { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
            {
              options.thimbles = genMerge.mkOption {
                type = genMerge.types.attrsOf genMerge.types.raw;
                default = { };
              };
              config.thimbles = {
                pewter.aspects = [ uses ];
                damask.aspects = [ "hem" ];
              };
            }
            (
              { config, ... }:
              {
                config.aspects = {
                  hem = stitch "hem";
                  selvage = genMerge.mkMerge [
                    (stitch "selvage")
                    second
                  ];
                  ruche.deep = genMerge.mkMerge [
                    (stitch "deep")
                    second
                  ];
                  by-name.includes = [ "selvage" ];
                  by-copy.includes = [ (bare config.aspects.selvage) ];
                  by-nested-copy.includes = [ (bare config.aspects.ruche.deep) ];
                };
              }
            )
          ]
          ++ extra
        )).config;
      projection = genDelivery.project { selectNodes = v: v.thimbles; } cnf config;
      at =
        thimble:
        let
          r = builtins.tryEval (
            let
              s =
                (genMerge.evalModuleTree { } (
                  [
                    {
                      options.stitches = genMerge.mkOption {
                        type = genMerge.types.listOf genMerge.types.str;
                        default = [ ];
                      };
                    }
                  ]
                  ++ projection.nodes.${thimble}.classes.couching or [ ]
                )).config.stitches;
            in
            builtins.deepSeq s s
          );
        in
        if r.success then builtins.sort builtins.lessThan r.value else "refused";
    in
    {
      pewter = at "pewter";
      damask = at "damask";
      facts = genAspects.projectionFacts cnf config.aspects;
    };
  seen = key: uses: removeAttrs (read key uses [ ]) [ "facts" ];
  broken = {
    pewter = "refused";
    damask = [ "hem" ];
  };
  sound = first: {
    pewter = builtins.sort builtins.lessThan [
      first
      "second"
    ];
    damask = [ "hem" ];
  };
  edge = builtins.head (read "coucing" "hem" [ ]).facts.treeEdgesOf.selvage;
in
{
  construct = [ "a-key-that-does-not-open-refuses-who-uses-the-aspect" ];
  check = asserts (
    builtins.all (uses: seen "coucing" uses == broken) [
      "selvage"
      "by-name"
      "by-copy"
      "by-nested-copy"
    ]
    # nobody uses the broken aspects
    &&
      seen "coucing" "hem" == {
        pewter = [ "hem" ];
        damask = [ "hem" ];
      }
    # the control: the key as it is declared
    && seen "couching" "by-name" == sound "selvage"
    && seen "couching" "by-nested-copy" == sound "deep"
    && edge.kind == "unknown"
    && edge.at == "selvage/coucing"
    && !(builtins.tryEval edge.target).success
    # a description is read by who reads it
    &&
      (read "couching" "selvage" [
        { config.aspects.selvage.description = "one"; }
        { config.aspects.selvage.description = "two"; }
      ]).pewter == [
        "second"
        "selvage"
      ]
  );
}
