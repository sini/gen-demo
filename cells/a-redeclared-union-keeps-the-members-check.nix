{
  asserts,
  genMerge,
  lib,
}:
let
  gt = genMerge.types;
  np = lib.types;
  union = types: element: types.either (types.listOf element) types.str;
  checked =
    n:
    let
      self = (np.addCheck np.int (x: x != n)) // {
        typeMerge = f: if f.name == "int" then self else null;
      };
    in
    union np self;
  joined = (union gt gt.int).typeMerge (checked 9).functor;
  read =
    n:
    let
      x =
        (lib.evalModules {
          modules = [
            { options.x = lib.mkOption { type = checked 7; }; }
            { options.x = lib.mkOption { type = joined; }; }
            { config.x = [ n ]; }
          ];
        }).config.x;
    in
    builtins.tryEval (builtins.deepSeq x x);
in
{
  construct = [ "a-redeclared-union-keeps-the-members-check" ];
  check = asserts (!(read 7).success && (read 8).value == [ 8 ] && !(read 9).success);
}
