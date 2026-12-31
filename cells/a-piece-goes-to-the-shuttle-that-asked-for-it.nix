# Two shuttles at one loom, bone and horn. The pattern gives the knot to bone alone; the knot is written
# `{ ... }:`, takes nothing, and names the tag, which takes the shuttle. So bone's tag is woven and horn's is not:
# the knot stands there once for each shuttle that asked, and says which one did. Each loom is read twice, by what
# its graph says and by what is woven.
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
  id = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  kinds = [
    "loom"
    "shuttle"
    "dye"
  ];
  parents = {
    chapel = null;
    market = null;
    bone = "chapel";
    horn = "chapel";
    reed = "market";
  };
  looms = lib.filterAttrs (_: parent: parent == null) parents;
  keyOf = n: if parents.${n} == null then "loom" else "shuttle";
  base = {
    nodeKinds = kinds;
    keySemantics = {
      weave.category = "class";
      omit.category = "cut";
    };
    moduleArgs = {
      config = true;
      lib = true;
    };
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  piece = n: { weave.marks = [ n ]; };
  weave = weaveIn parents;
  # `housed` are the looms and shuttles that the entity graph knows
  weaveIn =
    housed: aspects:
    let
      values =
        (genMerge.evalModuleTree { } [
          {
            options.aspects = (genAspects.mkAspectSchema base).mkAspectOption { };
            options.lambdas = genRules.lambdas;
          }
          (genRules.defunctionalize {
            cnf = base;
            declared = kinds;
            key = "gen-demo:a-piece-goes-to-the-shuttle-that-asked-for-it";
            lambdasPath = [ "lambdas" ];
            aspectPaths = [ [ "aspects" ] ];
          } { inherit aspects; })
        ]).config;
      cnf = base // {
        ref = genRules.mkApply {
          cnf = base;
          declared = kinds;
          inherit (values) lambdas;
        };
      };
      projected = genDelivery.project {
        selectNodes = _: builtins.mapAttrs (_: _: { aspects = [ "pattern" ]; }) looms;
        instances =
          genAspects.instancesFor cnf values.aspects
            {
              suppliers =
                lib.mapAttrs' (n: _: lib.nameValuePair (id n) { ${keyOf n} = n; }) parents
                // lib.mapAttrs' (n: _: lib.nameValuePair (id "dye/${n}") { dye = "dye-${n}"; }) looms;
              containment = builtins.mapAttrs (n: parent: {
                inherit parent;
                key = keyOf n;
                identity = id n;
                marked = false;
                bindings = { };
              }) housed;
              cuts = { };
            }
            (
              builtins.mapAttrs (n: _: {
                members = [ "pattern" ];
                sources = {
                  loom = id n;
                  dye = id "dye/${n}";
                };
              }) looms
            );
      } cnf values;
      marksOf =
        modules:
        lib.sort lib.lessThan
          (genMerge.evalModuleTree { } (
            [
              {
                options.marks = genMerge.mkOption {
                  type = genMerge.types.listOf genMerge.types.str;
                  default = [ ];
                };
              }
            ]
            ++ modules
          )).config.marks;
    in
    builtins.mapAttrs (
      n: _:
      let
        graph = projected.membershipGraph.${n};
      in
      {
        woven = marksOf (projected.nodes.${n}.classes.weave or [ ]);
        asked = marksOf (
          lib.filter (v: v != null) (
            map (i: (graph.itemAt i).entry.weave or null) (builtins.attrNames graph.items)
          )
        );
      }
    ) looms;
  both = marks: {
    woven = marks;
    asked = marks;
  };
  given = chapel: market: {
    chapel = both chapel;
    market = both market;
  };
  boneAlone = { shuttle, ... }: { includes = if shuttle == "bone" then [ "knot" ] else [ ]; };
  each = { shuttle, ... }: { includes = [ "knot" ]; };
  # the knot for each shuttle, and bone does without the tag
  boneWithout =
    { shuttle, ... }:
    {
      includes = [ "knot" ];
      omit = if shuttle == "bone" then [ "tag" ] else [ ];
    };
  names = xs: { ... }: { includes = xs; };
  tag = { shuttle, ... }: piece shuttle;
in
{
  construct = [ "a-piece-goes-to-the-shuttle-that-asked-for-it" ];
  check = asserts (
    weave {
      pattern = boneAlone;
      knot = names [ "tag" ];
      inherit tag;
    } == given [ "bone" ] [ ]
    # one knot further down
    &&
      weave {
        pattern = boneAlone;
        knot = names [ "loop" ];
        loop = names [ "tag" ];
        inherit tag;
      } == given [ "bone" ] [ ]
    # both ask, and one of them leaves the tag out
    &&
      weave {
        pattern = boneWithout;
        knot = names [ "tag" ];
        inherit tag;
      } == given [ "horn" ] [ "reed" ]
    # both ask and nobody leaves anything out
    &&
      weave {
        pattern = each;
        knot = names [ "tag" ];
        inherit tag;
      } == given [ "bone" "horn" ] [ "reed" ]
    # what the knot says of itself comes once for each shuttle that asked
    &&
      weave {
        pattern = each;
        knot = { ... }: piece "knot";
      } == given [ "knot" "knot" ] [ "knot" ]
    # a function that takes each loom's own dye, below one of the loom and one that takes nothing: its instance is
    # handed the dye alone, and speaks for its loom all the same, without an entity graph too
    &&
      weaveIn { } {
        pattern = { loom, ... }: {
          includes = [ ({ }: { includes = [ ({ dye, ... }: piece "${loom}-${dye}") ]; }) ];
        };
      } == given [ "chapel-dye-chapel" ] [ "market-dye-market" ]
  );
}
