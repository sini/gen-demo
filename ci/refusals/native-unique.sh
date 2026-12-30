# shellcheck shell=bash
native_unique='let
  g = (builtins.getFlake (toString ./.)).inputs.gen.lib.modules.merge;
  run = n: (g.evalModuleTree {} ([
    { options.loom = g.mkOption { type = g.types.unique { message = "Choose one weave."; } g.types.str; }; }
  ] ++ builtins.genList (i: { _file = "twill-${toString i}.nix"; config.loom = "satin"; }) n)).config.loom;
  caught = if (builtins.tryEval (run 2)).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 native-unique unplanted (one weave serves)" \
  "${native_unique/BODY/run 1}" 0 "" "$tmpdir/native-unique-green.err" 'satin'
check "T5 native-unique planted   (two identical weaves conflict)" \
  "${native_unique/BODY/run 2}" 1 "Choose one weave." "$tmpdir/native-unique-red.err"
check "T5 native-unique catchable  (the duplicate is a throw)" \
  "${native_unique/BODY/caught}" 0 "" "$tmpdir/native-unique-catch.err" 'CAUGHT'
