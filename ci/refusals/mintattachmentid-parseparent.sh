# shellcheck shell=bash
# ── row 22/23 -- `mintAttachmentId`/`parseParent`, the multi-parent EXTEND (gen-scope
# attachment-ID grammar). NOT a T5/ADR-0025 refusal row -- neither function names a door this
# file's `check` harness exercises by plant/unplant; it is placed here only because this is where
# the repo's "one let-prefixed base, `check`-call-per-arm" idiom and `nix eval --raw` harness
# already live, and because `refusals.sh` is the devshell command CI schedules (this file's own
# header). `shaft1`/`shaft2`/`heddle` are ADR-0035 weaving vocabulary, chosen distinct from
# `forged-registry-refuses-catchably`/`exporttypes-republished-functor`'s own `selvage`/`bobbin`/`warp`/`thread`/`bolt` family to stay visibly independent of
# that row rather than implying a jointly-verified shared fixture. ──
heddleBase='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  genScope = gen.lib.substrate.scope;
  kinds = genScope.mkKinds [
    (genScope.mkKind { } "shaft")
    (genScope.mkKind { } "heddle")
  ];
  built = genScope.mkRoots {
    parentGraph = genScope.graph.overlay
      (genScope.graph.edge {
        from = (genScope.mintAttachmentId "heddle" [ "shaft1" "shaft2" ] "shaft1");
        to = "shaft1";
      })
      (genScope.graph.edge {
        from = (genScope.mintAttachmentId "heddle" [ "shaft1" "shaft2" ] "shaft2");
        to = "shaft2";
      });
    kindById.shaft1 = "shaft"; kindById.shaft2 = "shaft";
    kindById."heddle@shaft1" = "heddle"; kindById."heddle@shaft2" = "heddle";
    decls.shaft1 = { }; decls.shaft2 = { };
    decls."heddle@shaft1" = { }; decls."heddle@shaft2" = { };
    kinds = kinds;
  };
  nodes = built.nodes;
in '

# `mintattachmentid-parseparent` -- O10's first three facts: both minted ids present, both `.parent` fields correct, and
# `parseParent` round-trips both directions plus the bare-root null case (spec §2.4/O10).
row_mintattachmentid_parseparent="$heddleBase"'builtins.toJSON {
  bothIdsPresent = builtins.elem "heddle@shaft1" (builtins.attrNames nodes) && builtins.elem "heddle@shaft2" (builtins.attrNames nodes);
  parentField1 = nodes."heddle@shaft1".parent;
  parentField2 = nodes."heddle@shaft2".parent;
  parseRoundTrip1 = genScope.parseParent "heddle@shaft1";
  parseRoundTrip2 = genScope.parseParent "heddle@shaft2";
  bareParseIsNull = genScope.parseParent "shaft1" == null;
}'
check "mintattachmentid-parseparent multi-parent attachment (both ids minted, both parent fields, parseParent round-trips, bare root parses null)" \
  "$row_mintattachmentid_parseparent" 0 "" \
  "$tmpdir/mintattachmentid-parseparent.err" \
  '{"bareParseIsNull":true,"bothIdsPresent":true,"parentField1":"shaft1","parentField2":"shaft2","parseRoundTrip1":"shaft1","parseRoundTrip2":"shaft2"}'

# `single-parent-id-stability` -- the fourth oracle fact, its own arm: a single-element `parents` list leaves `bareId`
# unchanged (the id-stability property, spec §2.2), a third root with exactly one parent.
row_single_parent_id_stability="$heddleBase"'builtins.toJSON (genScope.mintAttachmentId "spindle" [ "shaft1" ] "shaft1")'
check "single-parent-id-stability single-parent id stability (mintAttachmentId returns bareId unchanged when parents has exactly one member)" \
  "$row_single_parent_id_stability" 0 "" \
  "$tmpdir/single-parent-id-stability.err" \
  '"spindle"'
