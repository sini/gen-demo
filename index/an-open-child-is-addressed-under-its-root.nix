{
  title = "an open child is addressed under its root";
  adr = "0012, 0034";
  what = "`an-open-childs-include-element-is-not-its-hosts-identity`: an include element declares an open child (nixpkgs' `attrsOf` over the aspect submodule, its merge overridden to itself), and inside it an unnamed include element is spelled at the element's own address in the root grammar; the open child's addresses sit under its call's position, so the two are two keys and two minted ids, with an unnamed sibling distinct from both";
}
