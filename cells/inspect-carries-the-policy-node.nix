# `inspect-carries-the-policy-node` — C25 over C5's promoted seam head. The subject carries C5's
# mint as `minted`, so the seam head is a node in the IR beside the registered ones, with C5's
# minted identity, and its two edges carry a rule origin whose derivation is C5's seam rule.
{
  asserts,
  c25PolicyIr,
  seamHead,
  seamPromotion,
}:
{
  construct = [ "graph-interrogated" ];
  check = asserts (
    {
      node = builtins.filter (n: n.id == seamHead) c25PolicyIr.facts.nodes;
      edges = map (
        e: "${e.label}:${e.src}:${e.dst}:${if e.origin.promotions != [ ] then "rule" else "missing"}"
      ) (builtins.filter (e: e.src == seamHead) c25PolicyIr.facts.edges);
      heads =
        map (d: d.rule.head)
          (builtins.head
            c25PolicyIr.facts.origins.${
              builtins.toJSON [
                "thimble"
                seamHead
                "pewter"
              ]
            }.promotions
          ).derivations;
    } == {
      node = [
        {
          id = seamHead;
          kind = "seam";
          attrs = {
            inherit (seamPromotion.nodes.${seamHead}) identity;
            content = { };
          };
        }
      ];
      edges = [
        "bobbin:${seamHead}:grosgrain:rule"
        "thimble:${seamHead}:pewter:rule"
      ];
      heads = [ seamHead ];
    }
  );
}
