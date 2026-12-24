# `a-shared-origin-is-refused` — an origin names one source. `mill` listed twice at `mill` refuses the
# call, catchably. Contributors to one namespace are merged before `link` instead: `hem` and `cuff`
# both import the module keyed `selvedge`, and the one registry they make links at `bolt` with
# `selvedge` counted once. Without the check the first call answers.
{
  asserts,
  genLink,
  mill,
  mkSelvageRegistry,
  selvageFacets,
}:
let
  src = origin: reg: {
    registry = reg.config.aspects;
    keySemantics = selvageFacets;
    inherit origin;
  };
  names = sources: builtins.attrNames (genLink.link { } sources).nodes;
  refuses = sources: !(builtins.tryEval (builtins.deepSeq (names sources) null)).success;
  part = n: {
    imports = [
      {
        key = "selvedge";
        config.aspects.selvedge.selvageCap.provides = [ "warp" ];
      }
    ];
    config.aspects.${n}.includes = [ "selvedge" ];
  };
in
{
  construct = [ "federated-packaged-subgraph" ];
  check = asserts (
    refuses [
      (src [ "mill" ] mill)
      (src [ "mill" ] mill)
    ]
    &&
      names [
        (src [ "bolt" ] (mkSelvageRegistry [
          (part "hem")
          (part "cuff")
        ]))
      ] == [
        "bolt/cuff"
        "bolt/hem"
        "bolt/selvedge"
      ]
  );
}
