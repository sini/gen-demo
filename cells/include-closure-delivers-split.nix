# `include-closure-delivers-split` — C113. `probe` lists only `interfacing`, which
# has no `nixos` of its own in `corpus.nix`, includes `selvage`, and has a second definition that is
# a `{ config, ... }:` function (`gen-modules/interfacing.nix`). It receives exactly two `nixos`
# modules: `selvage`'s, through the include, and the function part's. Before delivery followed
# includes it received none; a walk over names alone gets one, losing the function part. `control`,
# listing `selvage` directly, receives its one module, which shows the predicate reads real content.
{
  asserts,
  includeProjection,
}:
let
  nodes = includeProjection.nodes;
  # Every declared class is a key, `[ ]` where the node has no content of it.
  populated = n: builtins.filter (c: n.classes.${c} != [ ]) (builtins.attrNames n.classes);
in
{
  construct = [ "node-receives-what-its-aspects-include" ];
  check = asserts (
    populated nodes.probe == [ "nixos" ]
    && builtins.length nodes.probe.classes.nixos == 2
    && populated nodes.control == [ "nixos" ]
    && builtins.length nodes.control.classes.nixos == 1
  );
}
