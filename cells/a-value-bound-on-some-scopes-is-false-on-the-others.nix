# `a-value-bound-on-some-scopes-is-false-on-the-others` — a plain value (`dye`) bound on one thimble of
# a loom and not on the other, and no declared coordinate list: the names are the ones the relation's
# `suppliers` hold.
#
#   D1 `tinted` tests `dye` and `undyed` its negation: each thimble receives exactly one of them.
#   D2 `stray` misspells the name (`dya`), which nobody supplies: the node that reaches it refuses.
#   D3 `mixed` tests the supplied name and the misspelt one, in both orders: refused in both, so the
#      order of the tests never hides the misspelling.
#   D4 the declared list answers D1 the same.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
  inputs,
}:
let
  inherit (genAspects) guard pred;
  entity = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  binding = n: inputs.gen.lib.substrate.identity.hashIdentity "argument-binding" [ "name" ] (_: n);
  marked = n: { nixos.marks = [ n ]; };
  dyed = pred.has "dye";
  defs = {
    tinted = guard dyed (marked "tinted");
    undyed = guard (pred.not dyed) (marked "undyed");
  };
  # Placed only where no list is declared: a declared list refuses the name when the guard is checked.
  misspelt = {
    stray = guard (pred.has "dya") (marked "stray");
    mixed = guard (pred.all [
      dyed
      (pred.has "dya")
    ]) (marked "mixed");
    mixedBack = guard (pred.not (
      pred.all [
        (pred.has "dya")
        dyed
      ]
    )) (marked "mixed");
  };
  thimble = n: {
    parent = "jacquard";
    key = "thimble";
    identity = entity n;
    marked = false;
    bindings = if n == "pewter" then { dye = binding "madder"; } else { };
  };
  sourcesOf = n: {
    loom = entity "jacquard";
    thimble = entity n;
  };
  marksAt =
    nodeKinds: members: n:
    let
      cnf = import ../aspect-cnf.nix // {
        inherit nodeKinds;
      };
      aspects =
        (genMerge.evalModuleTree { } [
          { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
          { aspects = defs // (if nodeKinds == null then misspelt else { }); }
        ]).config.aspects;
      instances =
        genAspects.instancesFor cnf aspects
          {
            suppliers = {
              ${entity "jacquard"}.loom = "jacquard";
              ${entity "pewter"}.thimble = "pewter";
              ${entity "damask"}.thimble = "damask";
              ${binding "madder"}.dye = "madder";
            };
            containment = {
              jacquard = {
                parent = null;
                key = "loom";
                identity = entity "jacquard";
                marked = false;
                bindings = { };
              };
              pewter = thimble "pewter";
              damask = thimble "damask";
            };
            cuts = { };
          }
          {
            pewter = {
              inherit members;
              sources = sourcesOf "pewter" // {
                dye = binding "madder";
              };
            };
            damask = {
              inherit members;
              sources = sourcesOf "damask";
            };
          };
      p =
        genDelivery.project
          {
            selectNodes = v: v.thimbles;
            inherit instances;
          }
          cnf
          {
            inherit aspects;
            thimbles = {
              pewter.aspects = members;
              damask.aspects = members;
            };
          };
    in
    (genMerge.evalModuleTree { } (
      [ { freeformType = genMerge.types.lazyAttrsOf genMerge.types.anything; } ]
      ++ p.nodes.${n}.classes.nixos
    )).config.marks;
  both = [
    "tinted"
    "undyed"
  ];
  refuses = v: !(builtins.tryEval (builtins.deepSeq v v)).success;
  split = nodeKinds: {
    pewter = marksAt nodeKinds both "pewter";
    damask = marksAt nodeKinds both "damask";
  };
  want = {
    pewter = [ "tinted" ];
    damask = [ "undyed" ];
  };
  d1 = split null == want;
  d2 = refuses (marksAt null [ "stray" ] "damask");
  d3 = refuses (marksAt null [ "mixed" ] "damask") && refuses (marksAt null [ "mixedBack" ] "damask");
  d4 =
    split {
      loom = true;
      thimble = true;
      dye = false;
    } == want;
in
{
  construct = [ "a-value-bound-on-some-scopes-is-false-on-the-others" ];
  inherit
    d1
    d2
    d3
    d4
    ;
  check = asserts (d1 && d2 && d3 && d4);
}
