# shellcheck shell=bash
row_spawn_claims='let
  f = builtins.getFlake (toString ./.);
  gen = f.inputs.gen.lib;
  x = (import (f.outPath + "/constructs/spawn-claims.nix") { genScope=gen.substrate.scope; }).spawnClaims;
  good = builtins.concatStringsSep "," x.byHost;
in BODY'
check "T5 spawn-claims unplanted (read the valid value)" \
  "${row_spawn_claims/BODY/good}" 0 "" "$tmpdir/spawn-claims-green.err" "db,web"
check "T5 spawn-claims planted (read ambiguous)" \
  "${row_spawn_claims/BODY/builtins.toJSON x.ambiguous}" 1 \
  "gen-scope: hosts 'db' and 'web' each spawn a child 'backup'. A spawned key is the child's id in the whole scope" "$tmpdir/spawn-claims-red.err"
