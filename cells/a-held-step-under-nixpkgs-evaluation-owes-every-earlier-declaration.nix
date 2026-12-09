# `a-held-step-under-nixpkgs-evaluation-owes-every-earlier-declaration` — den-hoag-0cw29. One option is declared four
# times under nixpkgs' `evalModules`: nixpkgs `listOf` over gen's `int`, nixpkgs `listOf int`, nixpkgs `listOf` over an
# int whose check rejects 7, then gen `listOf` over an author leaf whose check rejects 11 and whose relation is its own (a
# `typeMergeRel` gen did not construct). The fold holds once gen's list meets a nixpkgs one, and nixpkgs then asks the
# held record's `typeMerge` for each later step: the held record is owed by its debt (the declarations it folded), never
# by its own check, whose join is nixpkgs' list and owes none of them. So `[ 11 ]` and `[ 7 ]`, each rejected by one
# declaration, are refused, and `[ 3 ]`, which every declaration admits, is served.
{
  asserts,
  genMerge,
  lib,
}:
let
  t = lib.types;
  gt = genMerge.types;
  author =
    ok:
    genMerge.mkOptionType (
      lib.mkOptionType {
        name = "int";
        check = x: builtins.isInt x && ok x;
        merge = lib.mergeEqualOption;
        functor = t.defaultFunctor "int";
      }
      // {
        typeMergeRel =
          o: if (o.name or null) == "int" then { merged = gt.int; } else { refused = "not an int"; };
      }
    );
  read =
    v:
    let
      r = builtins.tryEval (
        let
          c =
            (lib.evalModules {
              modules = [
                { options.loom = lib.mkOption { type = t.listOf gt.int; }; }
                { options.loom = lib.mkOption { type = t.listOf t.int; }; }
                { options.loom = lib.mkOption { type = t.listOf (t.addCheck t.int (x: x != 7)); }; }
                { options.loom = lib.mkOption { type = gt.listOf (author (x: x != 11)); }; }
                { loom = v; }
              ];
            }).config;
        in
        builtins.deepSeq c.loom c.loom
      );
    in
    if r.success then { value = r.value; } else null;
in
{
  construct = [ "redeclared-option-accepts-only-what-every-declaration-accepts" ];
  check = asserts (
    map read [
      [ 11 ]
      [ 7 ]
      [ 3 ]
    ] == [
      null
      null
      { value = [ 3 ]; }
    ]
  );
}
