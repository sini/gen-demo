# `federated-guarded-include-has-a-row` — a-guarded-include-has-a-manifest-row-and-no-edge.
# `aspects.bartack.includes` (`gen-modules/corpus.nix`) holds a guard at position 1, between two
# references. A guard's targets are undecided until its condition is, so gen-link gives it no edge, and
# the manifest says which position was left out. The cell reads the corpus's own aspect tree and reds if
# the guard has no row, a row for another position or a second row, or if it gains an edge.
#
# The manifest resolves every edge of a federation. So `mill` is federated too, for `mill/stitch`, and
# of the corpus only `bartack` and the `hemline` it includes: `interfacing` holds an anonymous include,
# which gen-link refuses by name. `aspect-bartack-barestring-edge.nix` pins the three edges the same list does have.
{
  asserts,
  c16Cnf,
  genLink,
  genValues,
  mill,
  selvageFacets,
}:
let
  federated = genLink.link { } [
    {
      registry = { inherit (genValues.aspects) bartack hemline; };
      keySemantics = c16Cnf.keySemantics;
      origin = [ "corpus" ];
    }
    {
      registry = mill.config.aspects;
      keySemantics = selvageFacets;
      origin = [ "mill" ];
    }
  ];
  rowsOf = from: kind: builtins.filter (r: r.kind == kind && r.from == from) federated.manifest;
in
{
  construct = [ "a-guarded-include-has-a-manifest-row-and-no-edge" ];
  check = asserts (
    rowsOf "corpus/bartack" "guard" == [
      {
        kind = "guard";
        from = "corpus/bartack";
        fromKind = "aspect";
        position = 1;
      }
    ]
    # The list has four entries and three edges: the guard is the one without.
    && builtins.length genValues.aspects.bartack.includes == 4
    && builtins.length (builtins.filter (e: e.from == "corpus/bartack") federated.graph.edges) == 3
    # The controls: the decided foreign reference has its row, and a node that includes nothing has none.
    && map (r: r.to) (rowsOf "corpus/bartack" "includes") == [ "mill/stitch" ]
    && federated.nodes ? "corpus/hemline/placket"
    && rowsOf "corpus/hemline/placket" "guard" == [ ]
  );
}
