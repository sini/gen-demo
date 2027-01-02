# `an-option-of-an-aspect-holds-a-package` — a package holds itself, and an aspect module's option may be set to one: the
# thimble that uses the aspect reads the package, and the thimble that does not is served. Nothing looks for an aspect in
# the package. An aspect in an option beside the package is one: the control, where its misspelt class refuses the thimble that uses it,
# and no other. Red where a package in an option ends the evaluation of every thimble.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
}:
let
  orNull =
    type:
    genMerge.mkOption {
      type = genMerge.types.nullOr type;
      default = null;
    };
  keySemantics.couching.category = "class";
  cnf = {
    nodeKinds = [ "thimble" ];
    inherit keySemantics;
    aspectModules = [
      {
        options.needle = orNull genMerge.types.raw;
        options.lining = orNull (genAspects.aspectType { inherit keySemantics; });
      }
    ];
  };
  needle = derivation {
    name = "needle";
    system = "x86_64-linux";
    builder = "/bin/sh";
  };
  stitch = s: { couching.stitches = [ s ]; };
  # what `pewter`, which uses `hem`, and `damask`, which uses `selvage`, receive
  read =
    hem:
    let
      inherit
        (genMerge.evalModuleTree { } [
          { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
          {
            options.thimbles = genMerge.mkOption {
              type = genMerge.types.attrsOf genMerge.types.raw;
              default = { };
            };
            config.thimbles = {
              pewter.aspects = [ "hem" ];
              damask.aspects = [ "selvage" ];
            };
          }
          (
            { config, ... }:
            {
              config.aspects = {
                hem = hem config.aspects;
                selvage = stitch "selvage";
              };
            }
          )
        ])
        config
        ;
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
        if r.success then r.value else "refused";
    in
    {
      pewter = at "pewter";
      damask = at "damask";
    };
  # the class of `hem` reads the option
  sewn = value: aspects: {
    needle = value;
    couching.stitches = [ "with ${aspects.hem.needle.name}" ];
  };
  # an aspect in the option beside it, its class spelt `key`
  lined =
    key: aspects:
    sewn needle aspects
    // {
      lining.${key}.stitches = [ "lining" ];
    };
  sound = {
    pewter = [ "with needle" ];
    damask = [ "selvage" ];
  };
in
{
  construct = [ "an-option-of-an-aspect-holds-a-package" ];
  check = asserts (
    read (sewn needle) == sound
    && read (lined "couching") == sound
    && read (lined "coucing") == sound // { pewter = "refused"; }
    # a package that throws is its reader's alone
    &&
      read (
        _:
        {
          needle = {
            type = "derivation";
            name = "blunt";
            outPath = throw "no such needle";
          };
        }
        // stitch "hem"
      ) == {
        pewter = [ "hem" ];
        damask = [ "selvage" ];
      }
  );
}
