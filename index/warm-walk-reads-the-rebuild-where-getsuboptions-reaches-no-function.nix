{
  title = "the warm walk reads the rebuild where getSubOptions reaches no function";
  adr = "0039, 0034";
  what = "`warm-walk-reads-the-rebuild-where-getsuboptions-reaches-no-function`: a raw nixpkgs `spool` record whose `getSubOptions` is a functor set reaching no function (it returns 5) is walked through the record's rebuild over its own module set, the type nixpkgs' declaration merge holds: under gen's `attrsOf` and as a stripped `nullOr`, an unmoved instance is served warm, equal to cold, and a moved identity is refused as over the unmodified `spool`, where the walk used to call the field and abort uncatchably";
}
