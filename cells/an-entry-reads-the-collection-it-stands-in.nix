{
  asserts,
  genMerge,
  lib,
}:
let
  inherit (genMerge) mkOption types;
  turns =
    default:
    mkOption {
      type = types.int;
      inherit default;
    };
  rack =
    types.collectionOf
      {
        args = rack: { inherit rack; };
        finish = builtins.mapAttrs (name: spool: spool // { label = "${name}/${toString spool.turns}"; });
      }
      (
        types.submodule (
          { rack, ... }: {
            options.turns = turns (rack.raw.damask.turns + 1);
            options.beside = mkOption {
              type = types.str;
              default = rack.finished.damask.label;
            };
          }
        )
      );
  plain = types.attrsOf (types.submodule { options.welts = turns 3; });
  engines = [
    (genMerge.evalModuleTree { })
    (modules: lib.evalModules { inherit modules; })
  ];
  wound =
    eval: declared:
    (eval (
      [
        {
          options.spools = mkOption {
            apply = builtins.mapAttrs (_: spool: spool // { label = "applied"; });
          };
          config.spools = {
            damask = {
              turns = 7;
              beside = "-";
            };
            faille = { };
          };
        }
      ]
      ++ map (type: { options.spools = mkOption { inherit type; }; }) declared
    )).config.spools;
  faille =
    spools:
    let
      f = spools.faille;
    in
    [
      f.turns
      f.beside
      f.label
      (f.welts or 0)
    ];
in
{
  construct = [ "an-entry-reads-the-collection-it-stands-in" ];
  check = asserts (
    builtins.all (
      eval:
      faille (wound eval [ rack ]) == [
        8
        "damask/7"
        "applied"
        0
      ]
      &&
        builtins.all
          (
            declared:
            faille (wound eval declared) == [
              8
              "damask/7"
              "applied"
              3
            ]
          )
          [
            [
              rack
              plain
            ]
            [
              plain
              rack
            ]
          ]
      && !(builtins.tryEval (
        (wound eval [
          rack
          rack
        ]).faille.turns
      )).success
    ) engines
  );
}
