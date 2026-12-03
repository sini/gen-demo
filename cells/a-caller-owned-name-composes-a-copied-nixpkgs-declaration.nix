# `a-caller-owned-name-composes-a-copied-nixpkgs-declaration` — den-hoag-kztoq. gen-schema's
# `nameOption = "caller"`: an instance type built with it declares no `name` option, so a module
# copied from a nixpkgs submodule (`options.name` with `default = name` and a description) is the only
# declaration. The registry serves it at the id Schema's own declaration mints, and reflects the
# caller's description. Control: the same module with the knob omitted is refused (two declarations
# both state `default`), the open parity row the knob does not close.
{
  asserts,
  lib,
  genSchema,
  genMerge,
}:
let
  kinds = genSchema.evalSchema { } [
    { config.schema.skein.options.ply = genMerge.mkOption { type = genMerge.types.str; }; }
  ];
  copied =
    { name, ... }:
    {
      options.name = lib.mkOption {
        type = lib.types.str;
        default = name;
        description = "The skein's name.";
      };
    };
  skeins =
    o:
    genMerge.evalModuleTree { } [
      {
        options.skeins = genSchema.mkInstanceRegistry o kinds.skein;
        config.skeins.hank.ply = "two";
      }
    ];
  owned = skeins {
    nameOption = "caller";
    extraModules = [ copied ];
  };
  plain = skeins { };
  refuses = e: !(builtins.tryEval (builtins.deepSeq e null)).success;
in
{
  construct = [ "caller-owned-name" ];
  check = asserts (
    owned.config.skeins.hank.name == "hank"
    && owned.config.skeins.hank.ply == "two"
    &&
      owned.config.skeins.hank.id_hash
      == "skein:e5f8bf29fc07718aee615b8351ec0b043d3c2d7e47044b4dce33a37b68f99b03"
    && owned.config.skeins.hank.id_hash == plain.config.skeins.hank.id_hash
    && (owned.options.skeins.type.getSubOptions [ "skeins" ]).name.description == "The skein's name."
    # control: the copied module without the knob is refused
    && refuses (skeins { extraModules = [ copied ]; }).config.skeins.hank.id_hash
  );
}
