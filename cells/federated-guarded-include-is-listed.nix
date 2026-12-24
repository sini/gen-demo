# `federated-guarded-include-is-listed` — a-guarded-include-is-listed-and-adds-no-edge.
# `aspects.bartack.includes` (`gen-modules/corpus.nix`) holds a guard at position 1, between two
# references. A guard's targets are undecided until its condition is, so gen-link gives it no edge, and
# `link`'s result says which position was left out. The cell reads the corpus's own aspect tree and
# reds if the guard is not listed, is listed at another position, or gains an edge.
#
# `aspect-bartack-barestring-edge.nix` pins the three edges the same list does have.
{
  asserts,
  c16Cnf,
  genLink,
  genValues,
}:
let
  federated = genLink.link { } [
    {
      registry = genValues.aspects;
      keySemantics = c16Cnf.keySemantics;
      origin = [ "corpus" ];
    }
  ];
  guards = federated.conditionalIncludes;
  edgesOfBartack = builtins.filter (e: e.from == "corpus/bartack") federated.graph.edges;
in
{
  construct = [ "a-guarded-include-is-listed-and-adds-no-edge" ];
  check = asserts (
    guards."corpus/bartack" == [ { position = 1; } ]
    # The list has four entries and three edges: the guard is the one without.
    && builtins.length genValues.aspects.bartack.includes == 4
    && builtins.length edgesOfBartack == 3
    # The control: a federated node that includes nothing is not listed.
    && federated.nodes ? "corpus/hemline/placket"
    && !(guards ? "corpus/hemline/placket")
  );
}
