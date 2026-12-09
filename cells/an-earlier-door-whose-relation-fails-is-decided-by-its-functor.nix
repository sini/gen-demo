# `an-earlier-door-whose-relation-fails-is-decided-by-its-functor` — den-hoag-puvkv (ADR-0039). One option is declared
# by a nixpkgs `int` door (a `mkOptionType` named `int` over its own functor `int`) through gen-merge's door, and
# after it by gen's `int`. The door's author `typeMerge` answers `null`, throws or aborts. nixpkgs never asks the
# earlier declaration's relation, so its twin serves 4 in all three shapes. gen's fold step asked the earlier relation
# as a veto, so it refused the `null` and `throw` shapes and aborted, uncatchably, on `abort`. Where the door keys
# itself by its own type name, gen's decider and nixpkgs' read one key, so the step no longer asks it: gen serves
# what the twin serves in all three shapes. The control: a value both declarations reject stays refused, catchably.
# Red if the earlier relation is asked again: two shapes refuse and the third aborts the evaluation.
{
  asserts,
  genMerge,
  lib,
}:
let
  t = lib.types;
  g = genMerge.types;
  relations = {
    null = _: null;
    throw = _: throw "an earlier door's relation throws";
    abort = _: abort "an earlier door's relation aborts";
  };
  door =
    typeMerge:
    lib.mkOptionType {
      name = "int";
      check = builtins.isInt;
      merge = lib.mergeEqualOption;
      inherit typeMerge;
    };
  served =
    eval: mkOption: types: v:
    let
      r = builtins.tryEval (
        let
          x =
            (eval (
              builtins.genList (i: {
                _file = "/demo/selvage${toString i}.nix";
                options.selvage = mkOption { type = builtins.elemAt types i; };
              }) (builtins.length types)
              ++ [ { selvage = v; } ]
            )).config.selvage;
        in
        builtins.deepSeq x x
      );
    in
    if r.success then { value = r.value; } else null;
  gen = served (genMerge.evalModuleTree { }) genMerge.mkOption;
  ref = served (modules: lib.evalModules { inherit modules; }) lib.mkOption;
  shape =
    k:
    let
      d = door relations.${k};
    in
    gen [ (genMerge.mkOptionType d) g.int ] 4 == {
      value = 4;
    }
    && ref [ d t.int ] 4 == { value = 4; }
    && gen [ (genMerge.mkOptionType d) g.int ] "weft" == null;
in
{
  construct = [ "an-earlier-door-whose-relation-fails-is-decided-by-its-functor" ];
  check = asserts (shape "null" && shape "throw" && shape "abort");
}
