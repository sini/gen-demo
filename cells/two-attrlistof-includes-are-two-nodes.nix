# `two-attrlistof-includes-are-two-nodes` — two-attrlistof-items-are-two-declarations. Two unnamed include elements,
# one in each of two stock `attrListOf` items, are both served, with two keys and two ids, and `graphFacts` reads
# them as two nodes beside their host; two function-valued items share one id and are refused, not coalesced.
# Asserted as relations: the key holds the declaring file's path. Red where the bridge root's one seed carries no
# declaration coordinate: the two elements mint one id and `graphFacts` refuses them.
{ asserts, attrListItemIds }:
let
  inherit (attrListItemIds)
    items
    nodes
    funItems
    funRefused
    ;
  p = builtins.elemAt items 0;
  q = builtins.elemAt items 1;
  f = builtins.elemAt funItems 0;
  g = builtins.elemAt funItems 1;
in
{
  construct = [ "two-attrlistof-items-are-two-declarations" ];
  check = asserts (
    builtins.sort builtins.lessThan [
      p.description
      q.description
    ] == [
      "pin"
      "quill"
    ]
    && p.key != q.key
    && p.id_hash != q.id_hash
    && nodes == 3
    && f.id_hash == g.id_hash
    && funRefused
  );
}
