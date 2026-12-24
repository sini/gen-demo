# ── a gen-aspects guard chain is one guard ──
#
# A guard whose WHOLE body is another guard, or an `mkIf`, is one sequence of tests over one body: it
# checks, keys and fires as the one flat conjunction of the chain's tests, outer test first. A door's
# output is its node's body, known only at firing, so a chain the door returns is walked at that
# firing. Three declarations:
#
# - `guardChainNest`, `guard (has thimble) (guard (bobbin == damask) <body>)`, a whole-body chain;
# - `guardChainFlat`, the same written `guard (all [ (has thimble) (bobbin == damask) ]) <body>`;
# - `guardChainDoorNode`, a door node whose stub door returns `mkIf <the context's bobbin is damask>
#   <body>`.
{
  genAspects,
  genAlgebra,
  genMerge,
  inputs,
}:
let
  hashIdentity = inputs.gen.lib.substrate.identity.hashIdentity;
  T = genAlgebra.term hashIdentity;
  inherit (genAspects) guard pred;
  body = {
    description = "welt";
  };
  doorId =
    (T.refId {
      declared = {
        site = "basting";
        reads = [
          "thimble"
          "bobbin"
        ];
      };
    }).right;
in
{
  guardChainNest = guard (pred.has "thimble") (guard (pred.eq [ "bobbin" ] "damask") body);
  guardChainFlat = guard (pred.all [
    (pred.has "thimble")
    (pred.eq [ "bobbin" ] "damask")
  ]) body;
  guardChainDoorNode = guard (pred.has "thimble") (T.term.ref doorId);
  # The stub door: the framework side, which answers the one registration with an `mkIf` over the
  # context it is handed.
  guardChainCnf = {
    ref =
      {
        id,
        context,
        sources,
        captured,
      }:
      {
        right = {
          output = genMerge.mkIf ((context.bobbin or null) == "damask") {
            description = "basting-${context.thimble}";
          };
          scope = { };
        };
      };
  };
  guardChainSource = n: hashIdentity "entity" [ "name" ] (_: n);
  # The guards placed at aspect positions of gen-aspects' own schema, where each is checked.
  guardChainPlaced =
    let
      s = genAspects.mkAspectSchema { };
    in
    (genMerge.evalModuleTree { } [
      { options.schema = s.schemaOption; }
      (s.mkAspectModule { })
      {
        config.aspects = {
          nest = guard (pred.has "thimble") (guard (pred.eq [ "bobbin" ] "damask") body);
          flat = guard (pred.all [
            (pred.has "thimble")
            (pred.eq [ "bobbin" ] "damask")
          ]) body;
        };
      }
    ]).config.aspects;
}
