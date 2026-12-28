# `an-aspect-named-like-a-record-marker-is-an-aspect` — `coat` holds a nested aspect named `__guard`,
# `__keyRef` or `__bodyTerm`, the words the libraries write on records of their own. Each is an aspect
# as any other: it is declared, `graphFacts` lists it below `coat`, and `rack`, which includes `coat`,
# reads the same edge. Each answer is held against the one for the ordinary name `lining`, which is
# pinned as the control. An include `{ __bodyTerm = 42; }` is neither a term nor an aspect and is
# refused, catchably. Red where a reader takes the word's presence for the record's own mark: the
# declaration of `__guard` and the graph of all three end in an abort `tryEval` does not catch.
{
  asserts,
  genAspects,
  genMerge,
}:
let
  cnf.keySemantics.couching.category = "class";
  placed =
    modules:
    (genMerge.evalModuleTree { } (
      [ { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; } ] ++ modules
    )).config.aspects;
  view =
    name:
    let
      aspects = placed [
        { aspects.coat.${name}.description = "silk"; }
        ({ config, ... }: { aspects.rack.includes = [ config.aspects.coat ]; })
      ];
      facts = genAspects.graphFacts cnf aspects;
    in
    {
      inherit (aspects.coat.${name}) description key;
      nodes = builtins.sort builtins.lessThan facts.nodes;
      parent = facts.parentOf."coat/${name}";
      includes = facts.includesOf.rack;
    };
  ordinary = {
    description = "silk";
    key = "coat/lining";
    nodes = [
      "coat"
      "coat/lining"
      "rack"
    ];
    parent = "coat";
    includes = [ "coat" ];
  };
  renamed =
    name: builtins.fromJSON (builtins.replaceStrings [ "lining" ] [ name ] (builtins.toJSON ordinary));
  included =
    element:
    (genAspects.graphFacts cnf (placed [ { aspects.rack.includes = [ element ]; } ])).includesOf.rack;
  answers = v: (builtins.tryEval (builtins.deepSeq v v)).success;
in
{
  construct = [ "an-aspect-named-like-a-record-marker-is-an-aspect" ];
  check = asserts (
    view "lining" == ordinary
    && view "__guard" == renamed "__guard"
    && view "__keyRef" == renamed "__keyRef"
    && view "__bodyTerm" == renamed "__bodyTerm"
    && answers (included {
      description = "silk";
    })
    && !(answers (included {
      __bodyTerm = 42;
    }))
  );
}
