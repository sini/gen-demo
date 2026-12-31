# A label is a plain aspect whose list holds a function of the loom: every loom that has the label is named on it.
# A pattern, itself a function of the loom, brings the label, and the loom is named as if it listed the label itself:
# the pattern received nothing but the loom. A sampler is made for one weaver of the loom. For whom would the
# label below it stand, that weaver or the whole loom? Nobody says, so it is refused; once the loom reaches the
# label another way as well, it is the loom's.
{
  asserts,
  genAspects,
  genMerge,
  genDelivery,
  inputs,
  lib,
}:
let
  base = import ../aspect-cnf.nix;
  # beside the corpus's own keys, one that lists what is not to be visited below an aspect
  cnf = base // {
    keySemantics = base.keySemantics // {
      without.category = "cut";
    };
  };
  inherit (genAspects) guard pred;
  id = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  piece = n: { nixos.marks = [ n ]; };
  ofLoom = guard (pred.has "loom");
  ofWeaver = guard (
    pred.all [
      (pred.has "loom")
      (pred.has "weaver")
    ]
  );
  # What the loom `chapel` has with these members, asked of its graph and built from its content. Two weavers
  # work at it.
  weave =
    written: members:
    let
      aspects =
        (genMerge.evalModuleTree { } [
          { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
          { aspects = written; }
        ]).config.aspects;
      projected = genDelivery.project {
        selectNodes = _: { chapel.aspects = members; };
        instances =
          genAspects.instancesFor cnf aspects
            {
              suppliers = {
                ${id "chapel"}.loom = "chapel";
                ${id "ada"}.weaver = "ada";
                ${id "ben"}.weaver = "ben";
              };
              containment =
                let
                  entity = parent: key: n: {
                    inherit parent key;
                    identity = id n;
                    marked = false;
                    bindings = { };
                  };
                in
                {
                  chapel = entity null "loom" "chapel";
                  ada = entity "chapel" "weaver" "ada";
                  ben = entity "chapel" "weaver" "ben";
                };
              cuts = { };
            }
            {
              chapel = {
                inherit members;
                sources.loom = id "chapel";
              };
            };
      } cnf { inherit aspects; };
      built =
        lib.sort lib.lessThan
          (genMerge.evalModuleTree { } (
            [
              {
                options.marks = genMerge.mkOption {
                  type = genMerge.types.listOf genMerge.types.str;
                };
              }
            ]
            ++ projected.nodes.chapel.classes.nixos
          )).config.marks;
      try = builtins.tryEval (builtins.deepSeq built built);
      inherit (projected.membershipGraph.chapel) undecided;
    in
    {
      built = if try.success then try.value else "refused";
      # whether a question about the loom is still open
      isOpen = undecided.items != { } || undecided.roots.aspects != [ ];
    };
  has = built: {
    inherit built;
    isOpen = false;
  };
  refused = {
    built = "refused";
    isOpen = true;
  };

  labelled = {
    label = piece "label" // {
      includes = [ (ofLoom (piece "named")) ];
    };
    pattern = ofLoom { includes = [ "label" ]; };
    sampler = ofWeaver { includes = [ "label" ]; };
  };

  # The plain aspect `quiet` brings the frame without its bell; the frame's beam, a function of the loom, holds it.
  # `sampler` brings the same frame and cuts what it is told.
  framed = sampler: {
    bell = piece "bell";
    fringe = piece "fringe";
    frame.includes = [ (ofLoom (piece "beam" // { includes = [ "bell" ]; })) ];
    quiet = {
      without = [ "bell" ];
      includes = [ "frame" ];
    };
    trimmed = {
      without = [ "fringe" ];
      includes = [ "frame" ];
    };
    sampler = ofWeaver ({ includes = [ "frame" ]; } // sampler);
  };
in
{
  construct = [ "a-function-in-a-shared-list-is-the-looms-own" ];
  check = asserts (
    weave labelled [ "label" ] == has [
      "label"
      "named"
    ]
    # the same below a function that received only the loom
    && weave labelled [ "pattern" ] == weave labelled [ "label" ]
    # below one that was made for a weaver nobody says for whom it stands
    && weave labelled [ "sampler" ] == refused
    &&
      weave labelled [
        "sampler"
        "pattern"
      ] == weave labelled [ "label" ]

    # A cut that takes nothing away below the beam changes nothing.
    &&
      weave (framed { }) [
        "trimmed"
        "sampler"
      ] == has [
        "beam"
        "bell"
      ]
    # The loom's own way cuts the bell and the sampler's does not: the bell would be missing without a word.
    &&
      weave (framed { }) [
        "quiet"
        "sampler"
      ] == refused
    # Said on both ways it is gone, and listed by the loom it is there.
    &&
      weave (framed { without = [ "bell" ]; }) [
        "quiet"
        "sampler"
      ] == has [ "beam" ]
    &&
      weave (framed { }) [
        "quiet"
        "sampler"
        "bell"
      ] == has [
        "beam"
        "bell"
      ]
  );
}
