# shellcheck shell=bash
row_foreign_children='let
  f = builtins.getFlake (toString ./.);
  gen = f.inputs.gen.lib;
  x = (import (f.outPath + "/constructs/foreign-children.nix") { genMerge=gen.modules.merge; lib=f.inputs.nixpkgs.lib; }).foreignChildren;
  good = toString x.coerced.x;
in BODY'
check "T5 foreign-children unplanted (read the valid value)" \
  "${row_foreign_children/BODY/good}" 0 "" "$tmpdir/foreign-children-green.err" "7"
check "T5 foreign-children planted (read unique.addresses)" \
  "${row_foreign_children/BODY/builtins.toJSON x.unique.addresses}" 1 \
  "gen-merge: graph: option \`service': the nested trees at and below \`service' are folded by the foreign merge of \`unique'" "$tmpdir/foreign-children-red.err"
check "T5 foreign-children planted (read coerced.addresses)" \
  "${row_foreign_children/BODY/builtins.toJSON x.coerced.addresses}" 1 \
  "gen-merge: graph: option \`service': the nested trees at and below \`service' are folded by the foreign merge of \`coercedTo'" "$tmpdir/foreign-children-red1.err"
