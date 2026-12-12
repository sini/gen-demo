# `a-nested-submodule-reads-its-type-instance-lib` — a gen `submodule` built over one instance and evaluated
# inside another instance's evaluation serves its modules its OWN instance's `lib`, as nixpkgs' `submoduleWith`
# evaluates through its own `evalModules`; redeclared, the last declaration's instance in module order serves
# every declaration's modules. Each instance is a door, `inputs.gen.lib.instantiate { lib = <marked lib>; }`,
# and each shape is read on both engines: `gen` is that door's gen-merge, `twin` the marked lib's own nixpkgs
# module system. Every discriminating read also pins its literal, so a collapsed instance (every marker one
# value) cannot pass as agreement.
{
  asserts,
  inputs,
  lib,
  genMerge,
}:
let
  inst = m: lib.extend (_: _: { marker = m; });
  I = {
    A = inst "A";
    B = inst "B";
    C = inst "C";
    N = lib;
  };
  door = l: (inputs.gen.lib.instantiate { lib = l; }).modules.merge;
  gen = builtins.mapAttrs (_: door) I;
  twin = I;
  hostEval =
    E: mods:
    if E ? evalModuleTree then E.evalModuleTree { } mods else E.evalModules { modules = mods; };
  leaf = x: { lib, ... }: {
    options."from${x}" = lib.mkOption {
      type = lib.types.str;
      default = lib.marker or "NIXPKGS";
    };
  };
  decl = Es: x: { lib, ... }: {
    options.h = lib.mkOption { type = Es.${x}.types.submodule (leaf x); };
  };
  # one option `h` declared once per instance in `order`, under host `host`: its config and its docs
  witness =
    Es: host: order:
    let
      ev = hostEval Es.${host} (map (decl Es) order ++ [ { config.h = { }; } ]);
      sub = ev.options.h.type.getSubOptions [ "h" ];
      read = f: builtins.listToAttrs (map (x: lib.nameValuePair "from${x}" (f "from${x}")) order);
    in
    {
      config = read (n: ev.config.h.${n});
      docs = read (n: sub.${n}.default);
    };
  both = host: order: {
    gen = witness gen host order;
    twin = witness twin host order;
  };
  agree = w: w.gen == w.twin && w.gen.config == w.gen.docs;
  # a B submodule typing the host evaluation's own `_module` leaf: nixpkgs serves the host's `lib` there, its
  # own `_module` declaration (built on the host instance) being that option's last
  moduleLeaf =
    Es:
    (hostEval Es.A [
      {
        options._module = Es.A.mkOption {
          type = Es.B.types.submodule (
            { lib, ... }:
            {
              options.who = lib.mkOption {
                type = lib.types.str;
                default = lib.marker or "NIXPKGS";
              };
            }
          );
        };
      }
      (
        { config, ... }:
        {
          options.out = Es.A.mkOption {
            type = Es.A.types.raw;
            default = config._module.who;
          };
        }
      )
    ]).config.out;
  under = both "A" [ "B" ];
  unmarked = both "N" [ "A" ];
  ab = both "C" [
    "A"
    "B"
  ];
  ba = both "C" [
    "B"
    "A"
  ];
  published =
    (hostEval gen.A [
      { options.h = gen.A.mkOption { type = genMerge.types.submodule (leaf "P"); }; }
      { config.h = { }; }
    ]).config.h.fromP;
in
{
  construct = [ "a-nested-submodule-reads-its-type-instance-lib-3" ];
  check = asserts (
    agree under
    && under.gen.config == { fromB = "B"; }
    && agree unmarked
    && unmarked.gen.config == { fromA = "A"; }
    && agree ab
    &&
      ab.gen.config == {
        fromA = "B";
        fromB = "B";
      }
    && agree ba
    &&
      ba.gen.config == {
        fromA = "A";
        fromB = "A";
      }
    && published == "A"
    && moduleLeaf gen == moduleLeaf twin
    && moduleLeaf gen == "A"
  );
}
