# shellcheck shell=bash
# shellcheck disable=SC2154
# An override belongs on the containment chain. A sibling cannot shadow it.
# shellcheck disable=SC2016
row_node_bindings_agree_on_every_branch='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  ga = gen.lib.aspects.aspects;
  src = name: gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: name);
  fabric = src "fabric";
  loom = src "loom";
  blue = src "blue";
  red = src "red";
  read = parent: (ga.instancesFor { } { } {
    suppliers = {
      ${fabric}.fabric = "cloth";
      ${loom}.loom = "frame";
      ${blue}.dye = "blue";
      ${red}.dye = "red";
    };
    containment = {
      cloth = { key = "fabric"; identity = fabric; parent = null; marked = false; bindings.dye = blue; };
      frame = { key = "loom"; identity = loom; inherit parent; marked = false; bindings.dye = red; };
    };
    cuts = { };
  } { piece = { members = [ ]; sources = { inherit fabric loom; dye = red; }; }; }).innermost.piece;
  green = builtins.toJSON (read "cloth");
  planted = builtins.toJSON (read null);
  caught = if (builtins.tryEval planted).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 node-bindings-agree-on-every-branch unplanted (frame shadows its containing cloth)" \
  "${row_node_bindings_agree_on_every_branch/BODY/green}" 0 "" "$tmpdir/node-bindings-agree-on-every-branch-green.err" '["frame"]'
check "T5 node-bindings-agree-on-every-branch planted (unrelated cloth and frame disagree)" \
  "${row_node_bindings_agree_on_every_branch/BODY/planted}" 1 \
  "gen-aspects.instancesFor (node 'piece'): binds \`dye\` to another source than the containment coordinate of an entity it binds" \
  "$tmpdir/node-bindings-agree-on-every-branch-red.err"
check "T5 node-bindings-agree-on-every-branch catchable (the disagreement throws)" \
  "${row_node_bindings_agree_on_every_branch/BODY/caught}" 0 "" "$tmpdir/node-bindings-agree-on-every-branch-catch.err" 'CAUGHT'
