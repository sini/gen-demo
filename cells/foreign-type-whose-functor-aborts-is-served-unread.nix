# `foreign-type-whose-functor-aborts-is-served-unread` — den-hoag-autorandr-matrixof-abort-gexna (forcing inclusion). A
# foreign option type built with nixpkgs' `mkOptionType` whose `functor` names a binding the lib does not export (as
# nixos-26.11's autorandr `matrixOf` names `lib.types.elemTypeFunctor`) is read by nixpkgs at one declaration without
# its functor: nixpkgs forces `getSubModules` and the merge, never the functor, which it reads only from a second typed
# declaration. gen serves each read below at nixpkgs' value with the functor unread: the record under `nullOr`, under a
# nixpkgs submodule's option, and under gen's own `listOf`. Each conjunct is beside its nixpkgs twin.
{
  asserts,
  genMerge,
  lib,
}:
let
  t = lib.types;
  grommet =
    elemType:
    lib.mkOptionType {
      name = "grommet";
      check = xs: builtins.isList xs && builtins.all elemType.check xs;
      merge = lib.mergeOneOption;
      getSubModules = elemType.getSubModules;
      substSubModules = m: grommet (elemType.substSubModules m);
      functor = t.grommetFunctorUnexported "grommet" { inherit elemType; };
    };
  read =
    twin: type: v:
    (
      if twin then
        lib.evalModules {
          modules = [
            { options.eyelet = lib.mkOption { inherit type; }; }
            { eyelet = v; }
          ];
        }
      else
        genMerge.evalModuleTree { } [
          { options.eyelet = genMerge.mkOption { inherit type; }; }
          { eyelet = v; }
        ]
    ).config.eyelet;
  cells = twin: {
    nullOr = read twin (t.nullOr (grommet t.float)) [ 1.0 ];
    submodule = read twin (t.attrsOf (
      t.submodule {
        options.lace = lib.mkOption {
          type = t.nullOr (grommet t.float);
          default = null;
        };
      }
    )) { a.lace = [ 1.0 ]; };
    genList = read twin ((if twin then t else genMerge.types).listOf (grommet t.float)) [ [ 1.0 ] ];
  };
in
{
  construct = [ "foreign-type-whose-functor-aborts-is-served-unread" ];
  check = asserts (
    !(t ? grommetFunctorUnexported)
    && cells false == cells true
    &&
      cells false == {
        nullOr = [ 1.0 ];
        submodule.a.lace = [ 1.0 ];
        genList = [ [ 1.0 ] ];
      }
  );
}
