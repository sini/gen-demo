# `a-value-a-freeform-type-rejects-is-refused` — den-hoag-cjiq9 (ADR-0039). The freeform plane folds by the freeform
# type's raw callable, which reads neither a `verify` the record states beside it nor, in a stock container, an
# element's, so a value such a check rejects was served. In gen's own evaluation it is now refused where it is read:
# an element of a stock `attrsOf` over a copy of `int` whose `verify` rejects 7, and a container completed through
# `types.defineType` whose `verify` rejects a finished set. Names and a declared sibling stay readable, the passing
# values are served, and a `merge` an author replaced stays the fold, judged at what it returns. Red if either
# obligation is dropped: the 7 and the 9 are served.
{
  asserts,
  genMerge,
  lib,
}:
let
  M = genMerge;
  T = M.types;
  np = lib.types;
  run = modules: (M.evalModuleTree { } modules).config;
  read =
    v:
    let
      r = builtins.tryEval (builtins.deepSeq v v);
    in
    if r.success then r.value else "REFUSED";
  copy = T.int // {
    verify = v: if v == 7 then "a copy of int refuses 7" else T.int.verify v;
  };
  at =
    type: v:
    run [
      { freeformType = type; }
      v
    ];
  container = T.defineType (
    T.attrsOf T.anything // { verify = x: if x.n.a or 0 == 9 then "nine" else null; }
  );
  whole =
    v:
    run [
      {
        freeformType = container;
        options.limit = M.mkOption {
          type = T.int;
          default = 5;
        };
      }
      v
    ];
  nine = whole {
    n.a = 9;
    m.a = 4;
  };
  replaced = np.attrsOf copy // {
    merge = _: _: {
      k = 41;
      more = throw "asked";
    };
  };
in
{
  construct = [ "a-value-a-freeform-type-rejects-is-refused" ];
  check = asserts (
    read (at (np.attrsOf copy) { k = 7; }).k == "REFUSED"
    && (at (np.attrsOf copy) { k = 1; }).k == 1
    && builtins.attrNames (at (np.attrsOf copy) { k = 7; }) == [ "k" ]
    && read (at (np.attrsOf (np.listOf copy)) { k = [ 7 ]; }).k == "REFUSED"
    && read nine.n.a == "REFUSED"
    && read nine.m.a == "REFUSED"
    && nine.limit == 5
    &&
      builtins.attrNames nine == [
        "limit"
        "m"
        "n"
      ]
    && (whole { n.a = 3; }).n.a == 3
    && (at replaced { k = 7; }).k == 41
  );
}
