{
  title = "function pattern shape is read";
  what = "`function-pattern-shape-is-read`: the hub's `substrate.prelude.patternOf` reads a function's pattern as named, set with or without `...`, or primop, functor-aware like `functionArgs`, and says whether the pattern binds the whole argument, so a consumer tells `{ ... }:` from `x:` and `{ }:`, and `args@{ a, ... }:` from `{ a, ... }:`, without reading `builtins.toXML` itself";
}
