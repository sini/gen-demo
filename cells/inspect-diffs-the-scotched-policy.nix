# `inspect-diffs-the-scotched-policy` — C25, gen-inspect's two readings that answer without an
# inspector, over this corpus's own policy program.
#
# `diff` compares C5's IR with the withdrawn arm's, which asserts `scotched:pewter`: releasing the
# assertion adds the piping edge, the two edges of the promoted seam and the seam node, each edge
# with its rule's origin, and the same pair swapped removes them as identities alone.
#
# `verdicts` reads the program the inspector refuses: a rule making `scotched:pewter` the negation of
# the piping head closes a cycle, so the piping and seam heads are undefined while `nap:pewter` stays
# true with its derivation. The control is `ruleEdges`' refusal of that very model.
{
  asserts,
  c25Inspect,
  c25PolicyIr,
  c25WithdrawnIr,
  genProgram,
  pipingDeclarations,
  pipingHead,
  seamHead,
}:
let
  released = c25Inspect.diff {
    before = c25WithdrawnIr.facts;
    after = c25PolicyIr.facts;
  };
  swapped = c25Inspect.diff {
    before = c25PolicyIr.facts;
    after = c25WithdrawnIr.facts;
  };
  added = map (e: "${e.label}:${e.src}:${e.dst}") released.added.edges;

  cyclic = pipingDeclarations ++ [
    {
      head = "scotched:pewter";
      neg = [ pipingHead ];
      relata = [ "pewter" ];
    }
  ];
  model = genProgram.model {
    prior = null;
    program = genProgram.program [
      "pewter"
      "damask"
      "grosgrain"
      "faille"
    ] cyclic;
    interpretation = [ ];
    complete = true;
  };
  read =
    (c25Inspect.verdicts
      {
        inherit model;
        declarations = cyclic;
      }
      [
        pipingHead
        seamHead
        "nap:pewter"
      ]
    ).atoms;
in
{
  construct = [ "graph-interrogated" ];
  check = asserts (
    added == [
      "bobbin:${seamHead}:grosgrain"
      "piping:grosgrain:faille"
      "thimble:${seamHead}:pewter"
    ]
    && builtins.all (e: e.origin.derivations != [ ] || e.origin.promotions != [ ]) released.added.edges
    &&
      released.added.nodes == [
        {
          kind = "seam";
          id = seamHead;
        }
      ]
    &&
      released.removed == {
        edges = [ ];
        nodes = [ ];
      }
    && released.originChanged.edges == [ ]
    && swapped.removed.edges == map (e: removeAttrs e [ "origin" ]) released.added.edges
    && swapped.added.edges == [ ]
    && read.${pipingHead}.verdict == "undefined"
    && read.${seamHead}.verdict == "undefined"
    && read.${pipingHead}.evidence == "none"
    && read."nap:pewter".verdict == "true"
    && map (d: d.rule.head) read."nap:pewter".derivations == [ "nap:pewter" ]
    && !(builtins.tryEval (builtins.deepSeq (genProgram.ruleEdges model cyclic).reached true)).success
  );
}
