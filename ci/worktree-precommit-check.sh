#!/usr/bin/env bash
# gen-demo declaration for gen-harness's staged-tree commit hook (den-hoag-commit-hook-stash-
# shared-checkout-ddjy2, `lib.stagedCommitHook`, which retired the `post-checkout` provisioner of
# den-hoag-worktree-precommit-unreachable-0gsn0): a commit in a real LINKED worktree is judged on
# its staged tree by the one hook devshell entry writes at the common dir, and the commit never
# touches a byte the developer left unstaged. Run against a throwaway clone of THIS repository
# rather than the checkout the devshell is running in -- a real `git worktree add` and a real
# commit are the instrument, and neither belongs in the tree a developer is standing in.
#
# Planted/unplanted, as `ci/refusals.sh` does it, mirroring the construction rather than importing
# it: the installed hook is moved aside for one worktree (planted: the violating commit LANDS, so
# the refusal below is the hook's and nothing else's) and left in place for the next (unplanted:
# the same violating commit is refused, a clean one lands, and an unstaged edit survives both
# byte-identical -- the stash the old shim ran would have rewritten it inside the commit's window).
#
# The same instrument holds the `cells-root` hook (`ci/flake.nix`, den-hoag-6p8v8): a staged red
# cell is refused naming it, a green one lands, a deleted attributing cell or index entry is
# refused, a red cell already at HEAD does not refuse a commit touching another cell (the
# evaluation is restricted to the touched names), and with the hook disabled the red cell lands.
#
# Reached as the devshell command `worktree-check` (`ci/flake.nix`). Every exit is read UNPIPED.
# Requires the `ci/flake.nix` gen-harness input to carry `lib.stagedCommitHook`: the setup step
# refuses by name when devshell entry installs anything else.
set -u

cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
repo_root="$PWD"
fail=0

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

clone="$tmpdir/clone"
git clone --quiet "$repo_root" "$clone" || { echo "FAIL setup: clone failed"; exit 1; }

# Provision the common dir's hook once, exactly as a developer's first `nix develop` does.
if ! (cd "$clone/ci" && nix develop -c true) >"$tmpdir/provision.log" 2>&1; then
  echo "FAIL setup: main-tree devshell provisioning failed"
  sed -n '1,20p' "$tmpdir/provision.log"
  exit 1
fi
hook="$clone/.git/hooks/pre-commit"
if ! grep -qF '# gen-harness: staged-tree commit hook' "$hook" 2>/dev/null; then
  echo "FAIL setup: the staged-tree commit hook is not installed at the common dir after devshell entry"
  exit 1
fi

# $1 label, $2 worktree dir name, $3 wanted commit exit code, $4 the staging function (called with
# the worktree's path; non-zero refuses the arm as unstaged), then any number of EREs the commit
# output must each match. Each worktree carries an unstaged edit to a tracked file, and its bytes
# are compared after the commit whatever the commit's exit.
check_worktree() {
  local label="$1" wtdir="$2" want_exit="$3" stage="$4"
  shift 4
  local wt="$tmpdir/$wtdir"
  if ! git -C "$clone" worktree add "$wt" -b "$wtdir" >"$tmpdir/$wtdir-add.log" 2>&1; then
    echo "FAIL $label: git worktree add failed"
    sed -n '1,10p' "$tmpdir/$wtdir-add.log"
    fail=1
    return
  fi
  if ! "$stage" "$wt" >"$tmpdir/$wtdir-stage.log" 2>&1; then
    echo "FAIL $label: staging failed"
    sed -n '1,10p' "$tmpdir/$wtdir-stage.log"
    fail=1
    return
  fi
  printf 'an unstaged edit\n' >> "$wt/README.md"
  local before
  before=$(sha256sum "$wt/README.md")
  local out="$tmpdir/$wtdir-commit.out"
  git -C "$wt" commit -m "worktree-check: $label" >"$out" 2>&1
  local ec=$?
  if [ "$ec" != "$want_exit" ]; then
    echo "FAIL $label: commit exit $ec, wanted $want_exit"
    sed -n '1,30p' "$out"
    fail=1
    return
  fi
  local re
  for re in "$@"; do
    if ! grep -qE -- "$re" "$out"; then
      echo "FAIL $label: commit output does not match: $re"
      sed -n '1,30p' "$out"
      fail=1
      return
    fi
  done
  if [ "$(sha256sum "$wt/README.md")" != "$before" ]; then
    echo "FAIL $label: the unstaged edit to README.md changed across the commit"
    fail=1
    return
  fi
  echo "ok   $label (commit exit $ec, unstaged edit byte-identical)"
}

# An unordered-list marker and an emphasis marker mdformat rewrites in place, so a REAL formatter
# run over the staged tree is what refuses, not a missing config wearing a green hat.
bad=$'*emph* and\n* bullet\n'

stage_bad() { printf '%s' "$bad" > "$1/probe.md" && git -C "$1" add probe.md; }
stage_clean() { printf '*emph* and\n' > "$1/probe.md" && git -C "$1" add probe.md; }

# ── planted: the hook moved aside, so nothing gates the linked worktree and the violation lands.
mv "$hook" "$tmpdir/pre-commit.hidden"
check_worktree "planted (no hook at the common dir -> the violating commit lands)" \
  wt-planted 0 stage_bad
mv "$tmpdir/pre-commit.hidden" "$hook"

# ── unplanted: the installed hook judges the staged tree of each linked worktree.
check_worktree "unplanted violating (staged red -> commit refuses)" \
  wt-red 1 stage_bad "files were modified by this hook"
# Also the `cells-root` none arm (den-hoag-6p8v8): no cells/ or index/ path staged, so the hook's
# entry runs one `git diff` and no evaluation, and says so.
check_worktree "unplanted clean (staged green -> commit lands; cells-root: no eval)" \
  wt-green 0 stage_clean "cells-root: no cells/ or index/ file touched; no eval"

# ── cells-root (den-hoag-6p8v8): the root-plane checks of the cells/ and index/ files a commit
# touches. The planted cell is nixfmt-clean, so `treefmt` passes it and the planted arm below is
# the control that the red arm's refusal is `cells-root`'s.
red_cell='z6p8v8-planted-red'
stage_red_cell() {
  printf '%s\n' '{ asserts }: {' \
    '  construct = [ "a-caller-check-laid-on-a-door-return-survives-a-second-door" ];' \
    '  check = asserts false;' '}' > "$1/cells/$red_cell.nix" &&
    git -C "$1" add "cells/$red_cell.nix"
}
stage_green_cell() {
  cp "$1/cells/caller-check-on-a-door-return-re-doored.nix" "$1/cells/z6p8v8-green-copy.nix" &&
    git -C "$1" add cells/z6p8v8-green-copy.nix
}
# The only cell attributing its construct, and that construct's index entry: either deletion
# alone reds `construct-index`, and prek invokes no hook on a deletion-only commit unless the
# hook is `always_run`.
deleted='borrowed-relation-through-define-type-keeps-its-check'
stage_del_cell() { git -C "$1" rm -q "cells/$deleted.nix"; }
stage_del_index() { git -C "$1" rm -q "index/a-$deleted.nix"; }
# The restriction: a red cell already at HEAD (committed --no-verify, a test input inside this
# throwaway clone) is not among the names a commit touching another cell evaluates. A blanket
# root-plane run would refuse this commit.
stage_restriction() {
  stage_red_cell "$1" && git -C "$1" commit -q --no-verify -m "worktree-check: red cell at HEAD" &&
    stage_green_cell "$1"
}

check_worktree "cells-root red (a staged red cell -> commit refuses, naming it)" \
  wt-cell-red 1 stage_red_cell "^cells-root\.+Failed" "gen-demo: check '$red_cell' failed"
check_worktree "cells-root green (a staged green cell copy -> commit lands)" \
  wt-cell-green 0 stage_green_cell "^cells-root\.+Passed" \
  'cells-root: evaluating "z6p8v8-green-copy" "construct-index"$'
check_worktree "cells-root deletion (the only attributing cell deleted -> commit refuses)" \
  wt-cell-del 1 stage_del_cell "^cells-root\.+Failed" "check 'construct-index' failed"
check_worktree "cells-root deletion (an index entry deleted -> commit refuses)" \
  wt-index-del 1 stage_del_index "^cells-root\.+Failed" "check 'construct-index' failed"
check_worktree "cells-root restriction (red cell at HEAD untouched + staged green cell -> commit lands)" \
  wt-cell-restrict 0 stage_restriction "^cells-root\.+Passed" \
  'cells-root: evaluating "z6p8v8-green-copy" "construct-index"$'

# ── cells-root planted: the hook declared but disabled in the clone (`enable = false`) and the
# devshell re-entered, so the installed config carries no `cells-root`; the red cell lands.
if ! perl -0pi -e 's/(cells-root = \{\s*enable = )true;/${1}false;/' "$clone/ci/flake.nix" ||
  ! grep -qzE 'cells-root = \{\s*enable = false;' "$clone/ci/flake.nix"; then
  echo "FAIL cells-root planted: the seed (enable = false) did not apply"
  exit 1
fi
if ! (cd "$clone/ci" && nix develop -c true) >"$tmpdir/provision-planted.log" 2>&1; then
  echo "FAIL cells-root planted: re-provisioning failed"
  sed -n '1,20p' "$tmpdir/provision-planted.log"
  exit 1
fi
cfg=$(grep -oE '/nix/store/[^ "]*-pre-commit-config\.json' "$hook" | head -n 1)
if [ ! -f "$cfg" ] || grep -qF '"cells-root"' "$cfg"; then
  echo "FAIL cells-root planted: the installed hook's config ($cfg) is unreadable or still carries cells-root"
  exit 1
fi
check_worktree "cells-root planted (hook disabled -> the red cell lands)" \
  wt-cell-planted 0 stage_red_cell

exit $fail
