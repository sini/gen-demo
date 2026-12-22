# `a-staged-reader-sees-every-declaration-of-a-leaf-and-group` — one option `hem` declared by a nixpkgs `submodule`
# leaf (its own sub-option `welt`) and, from another module, by a group `hem.gusset`. A module reading `options.hem` at
# declaration time decides by the sub-option keys it sees whether a gen-typed option is declared at all, in both
# orders. Under `genMerge.evalModuleTree` it reads what nixpkgs' `lib.evalModules` reads, both keys; it used to read
# one declaring module's keys only.
{
  asserts,
  genMerge,
  lib,
}:
let
  t = lib.types;
  welt = lib.mkOption { type = t.str; };
  leaf.options.hem = lib.mkOption { type = t.submodule { options.welt = welt; }; };
  group.options.hem.gusset = welt;
  probe =
    { options, ... }:
    {
      _module.args.seen = builtins.attrNames (
        builtins.removeAttrs (options.hem.type.getSubOptions [ "hem" ]) [ "_module" ]
      );
    };
  # the reading declaration is gen's, and whether it is a declaration at all is decided by what the probe saw, so
  # the declaration fold reads the staged view
  reader =
    { seen, ... }:
    {
      options.seam =
        if seen == want then
          genMerge.mkOption {
            type = genMerge.types.str;
            default = "every declaration";
          }
        else
          throw "a-staged-reader-sees-every-declaration-of-a-leaf-and-group: saw ${builtins.toJSON seen}";
    };
  read =
    eng: parts:
    let
      modules = parts ++ [
        probe
        reader
      ];
      r = builtins.tryEval (
        let
          o =
            if eng == "gen" then
              genMerge.evalModuleTree { specialArgs = { inherit lib; }; } modules
            else
              lib.evalModules { inherit modules; };
        in
        o.config.seam
      );
    in
    if r.success then r.value else null;
  orders = [
    [
      leaf
      group
    ]
    [
      group
      leaf
    ]
  ];
  want = [
    "gusset"
    "welt"
  ];
in
{
  construct = [ "a-staged-reader-sees-every-declaration-of-a-leaf-and-group" ];
  check = asserts (
    map (read "gen") orders == map (read "ref") orders
    &&
      map (read "ref") orders == [
        "every declaration"
        "every declaration"
      ]
  );
}
