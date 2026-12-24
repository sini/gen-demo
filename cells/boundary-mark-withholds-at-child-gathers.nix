# `boundary-mark-withholds-at-child-gathers` — `loom` lists `warp` (sealed), `weft` (admits
# `parent` alone) and `selvage` (unsealed). A `"children"` gather from `loom` takes `weft` and
# `selvage`, since a child's own marks decide its `parent` edge; a `"siblings"` gather from `selvage`
# takes `weft`; the sealed `warp`, asking, gets none, since its own edge up is withheld. The listing
# `childrenIds` still reports all three in order. Red before the gathers read marks: they answered
# the whole list.
{
  asserts,
  childGather,
}:
{
  construct = [ "boundary-mark-withholds-at-child-gathers" ];
  check = asserts (
    childGather == {
      children = [
        "weft"
        "selvage"
      ];
      siblingsOfSelvage = [ "weft" ];
      siblingsOfWarp = [ ];
      listing = [
        "warp"
        "weft"
        "selvage"
      ];
    }
  );
}
