{
  asserts,
  genMerge,
  lib,
}:
let
  read =
    options:
    (genMerge.evalModuleTree { } [
      {
        inherit options;
        freeformType = lib.types.attrsOf lib.types.anything;
      }
      {
        config = {
          spindle = 42;
          spool = 7;
        };
      }
    ]).config;
  typed = read {
    spindle = {
      _type = "sample";
      x = 1;
    };
  };
  package = read {
    spindle = builtins.derivation {
      name = "thread";
      builder = "/bin/sh";
      system = "x86_64-linux";
    };
  };
  held = c: c.spool == 7 && !(builtins.tryEval c.spindle).success;
in
{
  construct = [ "a-raw-declaration-is-not-a-value" ];
  check = asserts (held typed && held package && (read { }).spindle == 42);
}
