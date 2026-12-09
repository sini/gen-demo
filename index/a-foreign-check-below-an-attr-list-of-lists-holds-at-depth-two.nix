{
  title = "a foreign check below an attr list of lists holds at depth two";
  adr = "0039";
  what = "`a-foreign-check-below-an-attr-list-of-lists-holds-at-depth-two`: nixpkgs' `attrListOf (listOf (addCheck S check))` over a gen `submodule` `S`, read through gen-merge's `evalModuleTree`, serves a definition the check accepts and refuses, catchably, one it rejects, where the check two containers down was dropped and the rejected definition served; the row `a-foreign-check-below-an-attr-list-of-lists-is-refused-by-name` reads the refusal's text, naming the option path and the definition's file";
}
