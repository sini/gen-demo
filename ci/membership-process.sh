#!/usr/bin/env bash
set -euo pipefail
version=$(nix-instantiate --version)
echo "evaluator: ${version%%$'\n'*}"
err=$(mktemp)
trap 'rm -f "$err"' EXIT
label=$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')
run() {
  local width=$1 demand=$2 expected=$3 count=$4 result rc=0 traces
  result=$(nix-instantiate --eval --strict --json --impure --expr '
    let hub = (builtins.getFlake (toString ./.)).inputs.gen;
    in import ./fixtures/applied-membership.nix {
      roster = hub.lib.roster;
      deliverySrc = hub.inputs.gen-delivery.outPath + "/lib";
      label = "'"$label"'";
      width = '"$width"';
      demand = "'"$demand"'";
    }' 2>"$err") || rc=$?
  if [[ $demand == poison ]]; then
    if [[ $rc != 1 ]] || ! grep -Fq 'error: IGLOO' "$err"; then
      cat "$err" >&2
      exit 1
    fi
    return
  fi
  if [[ $rc != 0 || $result != "$expected" ]]; then
    cat "$err" >&2
    echo "membership $width $demand: exit $rc, got $result, expected $expected" >&2
    exit 1
  fi
  traces=$(grep -Fxc "trace: $label" "$err") || [[ $? == 1 ]] || exit 2
  if [[ $traces != "$count" ]]; then
    echo "membership $width $demand: $traces compilations, expected $count" >&2
    exit 1
  fi
}
for width in 0 32; do
  run "$width" whole "$((width + 3))" 1
  run "$width" positive 1 1
  run "$width" two 3 1
  run "$width" lazy '"true"' 0
done
run 32 isolated 1 1
run 32 poison unused unused
echo "10 applied membership checks passed"
