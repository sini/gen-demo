{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
  genRules,
  inputs,
  lib,
}:
let
  askedFor = import ../fixtures/asked-for.nix {
    inherit
      genAspects
      genDelivery
      genMerge
      genRules
      inputs
      lib
      ;
  };
  tag = n: { marks = [ n ]; };
  options = E: T: {
    marks = E {
      type = T.listOf T.str;
      default = [ ];
    };
    lit = E {
      type = T.bool;
      default = false;
    };
  };
  # the two engines that a loom can be built by
  engines = {
    gen =
      modules:
      (genMerge.evalModuleTree { } (
        [ { options = options genMerge.mkOption genMerge.types; } ] ++ modules
      )).config;
    nixpkgs =
      modules:
      (lib.evalModules { modules = [ { options = options lib.mkOption lib.types; } ] ++ modules; })
      .config;
  };
  # The loom's own answer, where the pattern may ask it: `pattern loom` is the pattern's weave.
  woven =
    engine: written: pattern:
    let
      loom =
        engine
          (askedFor.weave {
            pieces = [ { pattern = written (pattern loom); } ];
          }).modules;
    in
    lib.concatStringsSep " " (lib.sort lib.lessThan loom.marks);
  ways = {
    plain = weave: { inherit weave; };
    function = weave: { loom, ... }: { inherit weave; };
    guard = weave: genAspects.guard (genAspects.pred.has "loom") { inherit weave; };
    named =
      weave:
      { loom, ... }:
      {
        includes = [
          {
            name = "inset";
            inherit weave;
          }
        ];
      };
  };
  everyWay =
    names: pattern: answer:
    lib.all (engine: lib.all (way: woven engine ways.${way} pattern == answer) names) (
      lib.attrValues engines
    );
  applied = [
    "function"
    "guard"
    "named"
  ];
in
{
  construct = [ "a-weave-in-pieces-is-each-of-them" ];
  check = asserts (
    everyWay (lib.attrNames ways) (
      _:
      lib.mkMerge [
        (tag "warp")
        ({ lib, ... }: tag "weft")
        { imports = [ (tag "fringe") ]; }
        (lib.mkIf false (tag "moth"))
      ]
    ) "fringe warp weft"
    # a condition may ask what the loom itself came to
    && everyWay applied (
      loom:
      lib.mkMerge [
        { lit = true; }
        (lib.mkIf loom.lit (tag "warp"))
        (lib.mkIf loom.lit ({ lib, ... }: tag "weft"))
      ]
    ) "warp weft"
  );
}
