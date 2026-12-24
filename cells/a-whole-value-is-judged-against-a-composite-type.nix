# `a-whole-value-is-judged-against-a-composite-type` — gen-merge's `verifyValue` judges a whole
# value against a composite option type in one call, `null` where gen's fold serves it and otherwise a string
# naming the failing position: `attrsOf (listOf (submodule { gusset : int }))` takes a `thimble` whose entries
# all state an int `gusset`, and refuses one whose second entry states a string there, naming `thimble`, the
# second entry and `gusset`. The fold agrees: it serves the first and refuses the second.
#
# A type whose own `merge` changes the definition is judged on the value it makes: `gauge` takes a number or its text,
# holds the number, and has no 22. `{ felt = "22"; }` is text the type takes, and becomes the 22 it does not, so it is
# never `null`: the refusal is the fold's own throw, read through `tryEval`. `{ felt = "23"; }` is `null`.
#
# Red before gen-merge published `verifyValue`: the attribute is missing, so the cell aborts. The `gauge` half is red
# before a type's own fold was run on a single definition: `"22"` was judged `null`.
{ asserts, genMerge }:
let
  T = genMerge.types;
  bolt = T.attrsOf (
    T.listOf (
      T.submodule {
        options.gusset = genMerge.mkOption { type = T.int; };
      }
    )
  );
  good.thimble = [ { gusset = 1; } ];
  bad.thimble = [
    { gusset = 1; }
    { gusset = "x"; }
  ];
  gauge = T.attrsOf (
    T.mkOptionType {
      name = "gauge";
      verify = v: if v == 22 then "there is no gauge 22" else null;
      merge = _: defs: builtins.fromJSON (toString (builtins.head defs).value);
    }
  );
  held =
    type: v:
    (genMerge.evalModuleTree { } [
      { options.value = genMerge.mkOption { inherit type; }; }
      { value = v; }
    ]).config.value;
  folds = type: v: (builtins.tryEval (builtins.deepSeq (held type v) true)).success;
  judgedFine =
    type: v:
    let
      r = builtins.tryEval (genMerge.verifyValue type v == null);
    in
    r.success && r.value;
in
{
  construct = [ "a-whole-value-is-judged-against-a-composite-type" ];
  check = asserts (
    genMerge.verifyValue bolt good == null
    &&
      genMerge.verifyValue bolt bad
      == "`thimble.\"[definition 1-entry 2]\".gusset': expected type 'int' but value \"x\" is of type 'string'"
    && folds bolt good
    && !(folds bolt bad)
    && judgedFine gauge { felt = "23"; }
    && held gauge { felt = "23"; } == { felt = 23; }
    && !(judgedFine gauge { felt = "22"; })
    && !(folds gauge { felt = "22"; })
  );
}
