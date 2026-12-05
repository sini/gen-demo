{
  title = "forwarded merges carrying a path deliver at depth";
  adr = "0025, 0032";
  what = "`forwarded-merges-carrying-a-path-deliver-at-depth`: gen-delivery's `forward` reads a merge ladder 64 levels deep whose merge routes carry a path (`importsAt [ \"sub\" ]`) to its value, each level's three spools one `sub` deeper, through the path-context walk; the row `a-forwarded-occurrence-at-two-paths-is-refused-by-name` reads an occurrence relayed to one target at two paths refused by name";
}
