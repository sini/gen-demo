# `each-definition-of-an-aspect-reaches-its-own`. An aspect is defined in more than one module, and
# one of the definitions is a function of the user. `loom` holds no user, `warp` holds `ann`, and
# `weft` holds `bob` and `cat`.
#
#   E1 `main`'s user definition beside an empty one: each user receives its part, and each host
#      receives it once for every user it holds, as the module system gives one aspect's
#      definitions. Before, the user's part was gone without a word wherever an empty definition
#      stood beside it.
#   E2 an authored empty list is a definition: `pick`'s user definition writes `includes = [ ]`,
#      which outranks the `mkDefault [ "y" ]` beside it wherever it holds, so `y` reaches `loom`
#      alone. Before, the empty list read as no definition and `y` reached every node.
#   E3 a node's classes are keyed by the declared classes: every node's `classes` has the key set
#      `gusset` and `nixos`, the declaration's, and `gusset`, which no aspect fills, is `[ ]`.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
  inputs,
  lib,
}:
let
  cnf = import ../aspect-cnf.nix // {
    nodeKinds = {
      host = true;
      user = true;
    };
  };
  inherit (genAspects) guard pred;
  mark = n: { nixos.marks = [ n ]; };
  hostOf = {
    ann = "warp";
    bob = "weft";
    cat = "weft";
  };
  hosts = [
    "loom"
    "warp"
    "weft"
  ];
  users = builtins.attrNames hostOf;
  nodes = hosts ++ users;
  isHost = n: builtins.elem n hosts;
  id =
    kind: n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: "${kind}/${n}");
  entity = parent: key: identity: {
    inherit parent key identity;
    marked = false;
    bindings = { };
  };
  aspects =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      { aspects.main = guard (pred.has "user") (mark "k"); }
      { aspects.main = { }; }
      { aspects.pick.includes = genMerge.mkDefault [ "y" ]; }
      { aspects.pick = guard (pred.has "user") { includes = [ ]; }; }
      { aspects.y = mark "y"; }
    ]).config.aspects;
  instances =
    genAspects.instancesFor cnf aspects
      {
        suppliers =
          lib.listToAttrs (map (h: lib.nameValuePair (id "host" h) { host = h; }) hosts)
          // lib.listToAttrs (map (u: lib.nameValuePair (id "user" u) { user = u; }) users);
        containment =
          lib.genAttrs hosts (h: entity null "host" (id "host" h))
          // builtins.mapAttrs (u: h: entity h "user" (id "user" u)) hostOf;
      }
      (
        lib.genAttrs nodes (n: {
          members = [
            "main"
            "pick"
          ];
          sources =
            if isHost n then
              { host = id "host" n; }
            else
              {
                host = id "host" hostOf.${n};
                user = id "user" n;
              };
        })
      );
  projected =
    genDelivery.project
      {
        selectNodes = v: v.nodes;
        inherit instances;
      }
      cnf
      {
        inherit aspects;
        nodes = lib.genAttrs nodes (_: {
          aspects = [
            "main"
            "pick"
          ];
        });
      };
  marksOf =
    modules:
    builtins.concatStringsSep " " (
      builtins.sort builtins.lessThan
        (lib.evalModules {
          modules = [
            {
              options.marks = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
              };
            }
          ]
          ++ modules;
        }).config.marks
    );
  read = lib.genAttrs nodes (n: marksOf projected.nodes.${n}.classes.nixos);
  keys = lib.genAttrs nodes (n: builtins.attrNames projected.nodes.${n}.classes);
  empty = lib.genAttrs nodes (n: projected.nodes.${n}.classes.gusset);
in
{
  construct = [
    "each-definition-of-an-aspect-reaches-its-own"
    "an-authored-empty-list-is-a-definition"
    "a-nodes-classes-are-keyed-by-the-declared-classes"
  ];
  check = asserts (
    read == {
      loom = "y";
      warp = "k";
      weft = "k k";
      ann = "k";
      bob = "k";
      cat = "k";
    }
    &&
      keys == lib.genAttrs nodes (_: [
        "gusset"
        "nixos"
      ])
    && empty == lib.genAttrs nodes (_: [ ])
  );
}
