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
  kinds = [
    "loom"
    "shuttle"
  ];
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
  # `aspects`, each loom listing what `lists` gives it, with the shuttles `shuttles.<loom>` at it: how many
  # instances the looms have together, what is woven at each, the aspects that carry it by the loom's graph,
  # and how many pieces a loom alone is asked to list.
  weaveAs = weaveWith { };
  weaveWith =
    shuttles: lists: aspects:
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
            suppliers = builtins.listToAttrs (
              map (n: lib.nameValuePair (id n) { loom = n; }) looms
              ++ map (n: lib.nameValuePair (id n) { shuttle = n; }) (lib.concatLists (lib.attrValues shuttles))
            );
            containment =
              let
                entity = parent: key: n: {
                  inherit parent key;
                  identity = id n;
                  marked = false;
                  bindings = { };
                };
              in
              lib.genAttrs looms (entity null "loom")
              // lib.concatMapAttrs (loom: ns: lib.genAttrs ns (entity loom "shuttle")) shuttles;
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
      marksOf =
        modules:
        lib.sort lib.lessThan
          (genMerge.evalModuleTree { } (
            [
              {
                options.marks = genMerge.mkOption {
                  type = genMerge.types.listOf genMerge.types.str;
                };
              }
            ]
            ++ modules
          )).config.marks;
      graph = projected.membershipGraph;
      entriesAt = n: map (i: (graph.${n}.itemAt i).entry) (builtins.attrNames graph.${n}.items);
    in
    {
      instances = builtins.length (builtins.attrNames instances.instantiates);
      reached = n: builtins.length (lib.concatLists (lib.attrValues instances.byNode.${n}.reaches));
      woven = lib.genAttrs looms (n: marksOf projected.nodes.${n}.classes.weave);
      asked = lib.genAttrs looms (
        n: marksOf (builtins.filter (v: v != null) (map (e: e.weave or null) (entriesAt n)))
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
  # the chapel has two shuttles, and the border stands there once for each; both name one knot
  knotted =
    knot:
    let
      s =
        weaveWith
          {
            chapel = [
              "bone"
              "horn"
            ];
          }
          (n: if n == "chapel" then [ "border" ] else [ "hem" ])
          {
            inherit knot;
            border = { shuttle, ... }: { includes = [ "knot" ]; };
            hem = piece "hem";
          };
    in
    {
      woven = s.woven.chapel;
      asked = s.asked.chapel;
    };
  times = marks: {
    woven = marks;
    asked = marks;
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
    # A knot that takes nothing is one knot, though two shuttles bring it: it is tied once, as a knot that is no
    # function is. While `{ ... }:` was an instance for each shuttle, it was tied twice.
    && knotted ({ ... }: piece "knot") == times [ "knot" ]
    && knotted ({ }: piece "knot") == times [ "knot" ]
    && knotted (piece "knot") == times [ "knot" ]
    # to have one for each shuttle, the knot names the shuttle
    &&
      knotted ({ shuttle, ... }: piece "knot") == times [
        "knot"
        "knot"
      ]
    # the market does not list the broken border, and is not stopped by it; the chapel is
    && broken.reached "market" == 1
    && !(builtins.tryEval (broken.reached "chapel")).success
  );
}
