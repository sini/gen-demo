# shellcheck shell=bash
row_guarded_plain='let
  f = builtins.getFlake (toString ./.);
  gen = f.inputs.gen.lib;
  x = (import (f.outPath + "/constructs/guarded-plain.nix") { genAspects=gen.aspects.aspects; genMerge=gen.modules.merge; inputs=f.inputs; }).guardedPlain;
  good = x.good;
in BODY'
check "T5 guarded-plain unplanted (read the valid value)" \
  "${row_guarded_plain/BODY/good}" 0 "" "$tmpdir/guarded-plain-green.err" "trim"
check "T5 guarded-plain planted (read bad)" \
  "${row_guarded_plain/BODY/builtins.toJSON x.bad}" 1 \
  "gen-aspects: aspect \`gore\`: undeclared aspect key 'nixso'" "$tmpdir/guarded-plain-red.err"
