# `unminted-pair-refused-by-name` — den-hoag-jv430 U4. A value carrying no `__mint` (a gen-merge
# `mkOptionType` record, a plain function) is decided only where it is provably the same value; an
# unminted pair that is not is refused by name at the comparison the caller invoked, never answered
# `false`:
#   1. `typeEq` over two `mkOptionType` constructions of one name and one check refuses by name;
#   2. `selectorEq` over two `when` selectors whose predicates are lambdas written apart refuses by
#      name;
#   3. a record carried through `anything` is the record (carry-whole): `typeEq`-true to the
#      original and to itself, and it declares an option as the original does.
# Live controls: the fixture's check discriminates, one binding still equals itself at both doors,
# so a relation refusing everything cannot pass.
{
  asserts,
  genMerge,
  genSelect,
}:
let
  inherit (genMerge.types) typeEq anything;
  even = v: builtins.isInt v && builtins.bitAnd v 1 == 0;
  a = genMerge.mkOptionType {
    name = "even";
    check = even;
  };
  b = genMerge.mkOptionType {
    name = "even";
    check = even;
  };
  refused = e: !(builtins.tryEval e).success;
  carried =
    (genMerge.evalModuleTree { } [
      { options.k = genMerge.mkOption { type = anything; }; }
      { config.k = a; }
    ]).config.k;
  declared =
    (genMerge.evalModuleTree { } [
      { options.o = genMerge.mkOption { type = carried; }; }
      { config.o = 4; }
    ]).config.o;
in
{
  construct = [ "unminted-pair-is-refused-by-name" ];
  check = asserts (
    a.check 4
    && !(a.check 3)
    && refused (typeEq a b)
    && typeEq a a
    && refused (genSelect.selectorEq (genSelect.when (id: ctx: true)) (genSelect.when (id: ctx: true)))
    && genSelect.selectorEq genSelect.star genSelect.star
    && typeEq carried a
    && typeEq carried carried
    && declared == 4
  );
}
