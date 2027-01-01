{
  asserts,
  authoredLeafGen,
  authoredLeafStock,
}:
{
  construct = [ "a-declared-leaf-runs-its-authored-merge" ];
  check = asserts (authoredLeafGen == 8 && authoredLeafStock == 8);
}
