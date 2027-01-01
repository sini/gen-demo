# ── a declared terminal slot is applied with the terminal's args. A rule contract's
# `terminals = [ { ctor; at; } ]` names a callback position in its fired declarations: gen-rules'
# door puts a nested id at that path and keeps the callback, and the terminal that realises the
# declaration calls `door { id; context; sources; args; }`. The callback is applied to `args` with
# Nix's own pattern semantics, so `{ modules, ... }@a` sees every argument. The same composition is
# built twice: with `plan` (the value the framework fires), where the terminal is answered from the
# planned firing, and with no plan, where it is recovered positionally. `args` at an id that names no
# slot, and a slot id without `args`, are refused by name.
{
  genRules,
  genProgram,
  genMerge,
}:
let
  D = [ "thimble" ];
  cnf = {
    nodeKinds = D;
    keySemantics.couching.category = "class";
    moduleArgs = {
      config = true;
      pkgs = true;
    };
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  contract = {
    emits = [ "instantiate" ];
    binds = [ ];
    suppresses = [ ];
    terminals = [
      {
        ctor = "realize";
        at = [
          "target"
          "instantiate"
        ];
      }
    ];
  };
  load = genRules.defunctionalize {
    inherit cnf;
    declared = D;
    key = "gen-demo:a-declared-terminal-slot-is-applied-with-the-terminals-args";
    lambdasPath = [
      "loom"
      "lambdas"
    ];
    aspectPaths = [
      {
        path = [
          "loom"
          "aspects"
        ];
        retainsLifts = false;
      }
    ];
    rulePaths = [
      {
        path = [
          "loom"
          "rules"
        ];
        inherit contract;
      }
    ];
  };
  loom =
    (genMerge.evalModuleTree { } [
      {
        options.loom.aspects = genMerge.mkOption {
          type = genMerge.lazyAttrsOf genMerge.raw;
          default = { };
        };
        options.loom.rules = genMerge.mkOption {
          type = genMerge.lazyAttrsOf genMerge.raw;
          default = { };
        };
        options.loom.lambdas = genRules.lambdas;
      }
      (load {
        loom.rules.gusset =
          { thimble, ... }:
          [
            {
              ctor = "realize";
              target = {
                name = "gusset-${thimble}";
                instantiate =
                  { modules, ... }@a:
                  {
                    inherit thimble;
                    names = builtins.sort builtins.lessThan (builtins.attrNames a);
                    count = builtins.length modules;
                  };
              };
            }
          ];
      })
    ]).config.loom;
  src = k: "entity:" + builtins.hashString "sha256" k;
  thimbles = [
    "pewter"
    "damask"
  ];
  body = genProgram.admit {
    name = "gusset";
    declared = D;
    clauses = [ loom.rules.gusset ];
  };
  rowOf = t: {
    context.thimble = t;
    sources.thimble = src t;
  };
  plan = {
    inherit body;
    at = map rowOf thimbles;
  };
  doorOf =
    planned:
    genRules.mkApply (
      {
        inherit (loom) lambdas;
        inherit cnf;
        declared = D;
      }
      // (if planned then { inherit plan; } else { })
    );
  terminalArgs = {
    pkgs = "PKGS";
    modules = [
      { }
      { }
    ];
  };
  read = r: if r ? left then { refused = r.left.code; } else r.right.output;
  arm =
    planned:
    let
      door = doorOf planned;
      at =
        t:
        let
          fired = genProgram.groundInstances {
            inherit door;
            inherit (rowOf t) sources;
          } (rowOf t).context body;
          realized = builtins.filter (d: d.ctor == "realize") fired;
          slot = (builtins.head realized).target.instantiate;
          call =
            extra:
            door (
              {
                id = slot.id;
              }
              // rowOf t
              // extra
            );
        in
        {
          slotIsId = builtins.isAttrs slot && slot ? id;
          served = read (call {
            args = terminalArgs;
          });
          noArgs = read (call { });
        };
    in
    {
      pewter = at "pewter";
      damask = at "damask";
      argsAtRoot = read (
        door (
          {
            id = loom.rules.gusset.body.id;
            args = terminalArgs;
          }
          // rowOf "pewter"
        )
      );
    };
in
{
  terminalSlotPlanned = arm true;
  terminalSlotUnplanned = arm false;
}
