# `a-callers-config-is-where-a-missing-argument-is-looked-up` — a submodule handed its parent's `config`
# through `specialArgs` reads an argument nothing else supplies from that `config`'s `_module.args`, as
# nixpkgs' `lib.evalModules` does: over a definition of its own, and where the argument names an option.
# An argument stated in `specialArgs` still wins. Each shape is read on both engines, and the literal is
# pinned, so two engines agreeing on the wrong set cannot pass.
{
  asserts,
  lib,
  genMerge,
}:
let
  read =
    {
      eval,
      mkOption,
      sub,
    }:
    let
      child =
        extra:
        (eval [
          { config._module.args.host = "parent"; }
          (
            { config, ... }:
            {
              options.guest = mkOption {
                type = sub ({ inherit config; } // extra) [
                  { config._module.args.host = "child"; }
                  (
                    { host, ... }:
                    {
                      options.${host} = mkOption { default = host; };
                    }
                  )
                ];
                default = { };
              };
            }
          )
        ]).config.guest;
    in
    {
      inherited = child { };
      stated = child { host = "stated"; };
    };
  gen = read {
    eval = genMerge.evalModuleTree { };
    inherit (genMerge) mkOption;
    sub = args: mods: (genMerge.types.submodule mods).withArgs args;
  };
  twin = read {
    eval = modules: lib.evalModules { inherit modules; };
    inherit (lib) mkOption;
    sub = specialArgs: modules: lib.types.submoduleWith { inherit modules specialArgs; };
  };
in
{
  construct = [ "a-callers-config-is-where-a-missing-argument-is-looked-up" ];
  check = asserts (
    gen == twin
    &&
      gen == {
        inherited.parent = "parent";
        stated.stated = "stated";
      }
  );
}
