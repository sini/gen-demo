# `agreeing-contributions-keep-their-store-dependencies` — `==` does not see string context, so a
# collapse of agreeing values is a quotient (ADR-0034): the kept value carries every contributor's
# store dependencies.
#   1. A kind whose `foldFragments` is `folds.same`, and two claims in one dedup group whose fragments
#      are one text ("x") built from two different `toFile` paths, read through `resolveClaims`:
#      the resolved string carries 2 paths.
#   2. Two `mintStrata` emitters of one node agreeing on such a content string: the collapsed node's
#      string carries 2 paths.
#   3. LIVE CONTROL, same run: the first claim's own string carries 1, so the 2 above is the union
#      and not a fixture that already held both.
# Red before the collapse kept the union: both 1 and 2 read 1 (the first contributor's only).
{
  asserts,
  genScope,
}:
let
  inherit (genScope) folds;
  twin = name: builtins.substring 0 0 (builtins.toFile name name) + "x";
  texts = [
    (twin "tulle-a")
    (twin "tulle-b")
  ];
  contexts = s: builtins.length (builtins.attrNames (builtins.getContext s));
  resolved =
    (genScope.resolveClaims { }
      (genScope.mkKinds [
        (genScope.mkKind {
          dedupKey = _: "one-group";
          foldFragments = folds.same;
          resolve = c: _: { resources.trim = c.trim; };
        } "ribbon")
      ])
      (
        builtins.genList (
          i:
          genScope.mkClaim {
            kind = "ribbon";
            subject = {
              id_hash = "tulle-${toString i}";
              name = "tulle-${toString i}";
            };
            trim = builtins.elemAt texts i;
          }
        ) 2
      )
    ).resources.ribbon.trim;
  emit = site: trim: {
    pass = 0;
    identifier = "organza";
    kind = "ribbon";
    relata = { };
    content = { inherit trim; };
    inherit site;
  };
  minted =
    (genScope.mintStrata { } [
      (emit "c:organza-a" (builtins.elemAt texts 0))
      (emit "c:organza-b" (builtins.elemAt texts 1))
    ]).nodes.organza.content.trim;
in
{
  construct = [ "agreeing-contributions-keep-their-store-dependencies" ];
  check = asserts (
    contexts resolved == 2 && contexts minted == 2 && contexts (builtins.head texts) == 1
  );
}
