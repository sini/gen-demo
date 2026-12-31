# A border every loom weaves alike, written `{ ... }:`: it takes nothing from the loom, says so in its header, and
# is one piece of work for both looms. Inside it stands a function that does take the loom: the name woven into
# the border is each loom's own, though the border around it is shared.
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
  looms = [
    "chapel"
    "market"
  ];
  kinds = [ "loom" ];
  base = {
    nodeKinds = kinds;
    keySemantics.weave.category = "class";
    moduleArgs = {
      config = true;
      lib = true;
    };
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  piece = n: { weave.marks = [ n ]; };
  # `aspects`, each loom listing what `lists` gives it: how many instances the looms have together, what is
  # woven at each, and how many pieces a loom alone is asked to list.
  weaveAs =
    lists: aspects:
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
            key = "gen-demo:a-body-that-takes-nothing";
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
      instances =
        genAspects.instancesFor cnf values.aspects
          {
            suppliers = builtins.listToAttrs (map (n: lib.nameValuePair (id n) { loom = n; }) looms);
            containment = { };
            cuts = { };
          }
          (
            lib.genAttrs looms (n: {
              members = lists n;
              sources.loom = id n;
            })
          );
      projected = genDelivery.project {
        selectNodes =
          _:
          lib.genAttrs looms (n: {
            aspects = lists n;
          });
        inherit instances;
      } cnf values;
    in
    {
      instances = builtins.length (builtins.attrNames instances.instantiates);
      reached = n: builtins.length (lib.concatLists (lib.attrValues instances.byNode.${n}.reaches));
      woven = lib.genAttrs looms (
        n:
        lib.sort lib.lessThan
          (genMerge.evalModuleTree { } (
            [
              {
                options.marks = genMerge.mkOption {
                  type = genMerge.types.listOf genMerge.types.str;
                };
              }
            ]
            ++ projected.nodes.${n}.classes.weave
          )).config.marks
      );
    };
  bothList = weaveAs (_: [ "border" ]);
  name = { loom, ... }: piece "name-${loom}";
  body = piece "border" // {
    includes = [ name ];
  };
  own = lib.genAttrs looms (n: [
    "border"
    "name-${n}"
  ]);
  counted = border: { inherit (bothList { inherit border; }) instances woven; };
  # the chapel alone lists a border that cannot be opened
  broken = weaveAs (n: if n == "chapel" then [ "border" ] else [ "hem" ]) {
    border = { ... }: throw "the border was opened";
    hem = { ... }: piece "hem";
  };
in
{
  construct = [ "a-body-that-takes-nothing-is-shared-by-every-loom" ];
  check = asserts (
    # one border for both looms, and in it a name for each
    counted ({ ... }: body) == {
      instances = 3;
      woven = own;
    }
    # with nothing inside that takes the loom, one instance is all there is
    &&
      counted ({ ... }: piece "border") == {
        instances = 1;
        woven = lib.genAttrs looms (_: [ "border" ]);
      }
    # a header that binds what it is handed may read the loom: a border for each, and the same cloth
    &&
      counted (args@{ ... }: body) == {
        instances = 2;
        woven = own;
      }
    # at a class key, the function inside is each loom's own too
    &&
      counted ({ ... }: { weave = { loom, ... }: { marks = [ "name-${loom}" ]; }; }) == {
        instances = 3;
        woven = lib.genAttrs looms (n: [ "name-${n}" ]);
      }
    # the market does not list the broken border, and is not stopped by it; the chapel is
    && broken.reached "market" == 1
    && !(builtins.tryEval (broken.reached "chapel")).success
  );
}
