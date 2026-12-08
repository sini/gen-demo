#!/usr/bin/env bash
# T5 (ADR-0025) -- one plant per enforcer, refused BY NAME. `builtins.tryEval` cannot read a
# refusal's message (that is a property of the builtin, not of Nix -- `den-hoag-9mo`), so the
# by-name half runs here, out of band, rather than as a `checks` cell. Each plant mirrors the
# construction its own named construct in `constructs/` uses -- never imports it, since a
# standalone plant must not perturb the corpus's own declarations -- and every probe below is run
# BOTH planted (must refuse, by name) and unplanted (must not refuse), because a construction that
# refused unconditionally would pass the planted arm for the wrong reason. Every exit is read
# UNPIPED: a piped `$?` reports the last stage of the pipe, not nix's.
#
# THE ROWS ARE FILES. Every `ci/refusals/*.sh` is one row (or one group of rows sharing a prelude),
# named for the row (den-hoag-nv8fd) and sourced below in file-name order; this script holds only the `check`
# function, the engines, the cross-row control and the exit. A new row lands by adding one file --
# see README.md, "Adding a construct, a cell or a refusal row".
#
# TWO ENGINES, ONE VERDICT. Sourcing a row only RECORDS its arms; every arm is then evaluated by
# one of two engines and judged by the one `verdict` function below, in the rows' order.
#   nej      ONE `nix-eval-jobs` run over every arm (den v1's `ci.bash`): each worker evaluates the
#            corpus flake ONCE, where a `nix eval` per arm re-evaluated the hub library per arm
#            (~3 s each, ~11 min a run). tryEval cannot read a message, but nix-eval-jobs does not
#            need it to: an arm left to throw UNCAUGHT comes back in the job's own `error` field
#            with its full message, which is what the by-name grep reads.
#   process  one `nix eval --impure --raw` per arm, `REFUSALS_JOBS` at a time.
# `nej` is the default. nix-eval-jobs links its OWN evaluator, pinned by nixpkgs rather than by the
# CI matrix, so it reads a message in that evaluator's words and no other: every CI column sets
# `REFUSALS_ENGINE=process` (.github/workflows/ci.yml) and so reads each refusal under the
# evaluator the column installed. The header line names the engine and the evaluator it ran under.
#
# Reached as the devshell command `refusals` (`ci/flake.nix`), which is what makes the plane
# schedulable: the workflow runs it, and `ci/tests/refusals-pairing.nix` holds the pairing above
# to a cell so a row that loses an arm reds `nix flake check ./ci` rather than passing quietly.
set -u

# Run from the repository root. Every probe below is written `builtins.getFlake (toString ./.)`,
# which an arm run by hand resolves against the CWD; both engines replace it with the one source
# resolved below ("the corpus source"), and a row's relative path literal still resolves here.
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
root="$PWD"
fail=0

# A fresh dir per run -- two concurrent `refusals` runs no longer collide on a fixed /tmp name.
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

# den v1's caps: workers bounded so an arm that runs away cannot take the host's memory with it.
workers="${REFUSALS_JOBS:-$(($(nproc) < 8 ? $(nproc) : 8))}"

# $1 label, $2 nix expr, $3 wanted exit code, $4 required stderr substring (empty = none checked),
# $5 file to capture this row's stderr into (for the cross-row control at the end),
# $6 wanted stdout, exact match (empty = none checked -- the planted arms, which refuse before
# producing a value; every unplanted arm passes one, so a construction that refused everything
# cannot pass this arm by exiting 0 with the wrong (or no) value).
labels=() exprs=() want_exits=() want_greps=() errfiles=() want_stdouts=() arm_opts=()
# A row that needs an evaluator setting (a warning that must abort, say) fills `nixopts` before its
# `check` calls and empties it after. Such an arm runs as a process: nix-eval-jobs takes its options
# once for the whole run.
nixopts=()
check() {
  labels+=("$1")
  exprs+=("$2")
  want_exits+=("$3")
  want_greps+=("$4")
  errfiles+=("$5")
  want_stdouts+=("${6:-}")
  arm_opts+=("${nixopts[*]:-}")
}

# Arm $1's verdict, from the exit code, stdout and stderr its engine left in `$tmpdir/arm$1.*` and
# its errfile. An arm with no exit code left behind was never evaluated, and reds as such.
verdict() {
  local i="$1"
  local label="${labels[$i]}" want_exit="${want_exits[$i]}" want_grep="${want_greps[$i]}"
  local errfile="${errfiles[$i]}" want_stdout="${want_stdouts[$i]}"
  local ec out
  ec="$(cat "$tmpdir/arm$i.ec" 2>/dev/null)" || ec="none (the arm was never evaluated)"
  out="$(cat "$tmpdir/arm$i.out" 2>/dev/null)"
  if [ "$ec" != "$want_exit" ]; then
    echo "FAIL $label: exit $ec, wanted $want_exit"
    sed -n '1,5p' "$errfile"
    fail=1
    return
  fi
  if [ -n "$want_grep" ] && ! grep -qF "$want_grep" "$errfile"; then
    echo "FAIL $label: required substring not in stderr"
    echo "  wanted: $want_grep"
    fail=1
    return
  fi
  if [ -n "$want_stdout" ] && [ "$out" != "$want_stdout" ]; then
    echo "FAIL $label: stdout mismatch"
    echo "  wanted: $want_stdout"
    echo "  got:    $out"
    fail=1
    return
  fi
  echo "ok   $label (exit $ec)"
}

# ── the rows ──
# `nullglob`, and a count, because an unmatched glob is otherwise passed through as its own literal
# text: `.` of it fails, and a run that sourced NO row would print only the control and exit 0 --
# the plane reading clean because it measured nothing.
shopt -s nullglob
rowfiles=(ci/refusals/*.sh)
if [ "${#rowfiles[@]}" -eq 0 ]; then
  echo "FAIL rows: no row file under ci/refusals/ -- nothing was measured"
  exit 1
fi
mapfile -t rowfiles < <(printf '%s\n' "${rowfiles[@]}" | sort -V)
for rowfile in "${rowfiles[@]}"; do
  # shellcheck source=/dev/null
  . "$rowfile" || {
    echo "FAIL $rowfile: did not source cleanly"
    fail=1
  }
done

# ── the engines ──
engine="${REFUSALS_ENGINE:-nej}"
case "$engine" in
nej) echo "engine: nej (evaluator: nix-eval-jobs' own; $workers workers)" ;;
process) echo "engine: process (evaluator: $(nix --version); $workers at a time)" ;;
*)
  echo "FAIL engine: REFUSALS_ENGINE is '$engine', not nej or process"
  exit 1
  ;;
esac

# ── opt-in timings, the clock (REFUSALS_TIMINGS only). Monotonic where the shell can read one without a fork
# (/proc/uptime, 10 ms steps); bash's wall-clock EPOCHREALTIME where it cannot; every row names which (`clk`).
tclk=
if [ -n "${REFUSALS_TIMINGS:-}" ]; then
  if { read -r tclk _ </proc/uptime; } 2>/dev/null && [[ $tclk == +([0-9]).[0-9][0-9] ]]; then
    tclk=mono
  elif [[ ${EPOCHREALTIME:-} == +([0-9])[.,][0-9][0-9][0-9]* ]]; then
    tclk=wall
  else
    tclk=none
  fi
fi
# $1 <- now, in ms on that clock; `?` where it cannot be read.
tnow() {
  local u _ f
  case "$tclk" in
  mono)
    if { read -r u _ </proc/uptime; } 2>/dev/null && [[ $u == +([0-9]).[0-9][0-9] ]]; then
      printf -v "$1" '%s' "$((10#${u/./} * 10))" && return
    fi
    ;;
  wall)
    u="${EPOCHREALTIME:-}" f="${EPOCHREALTIME:-}" f="${f#*[.,]}"
    if [[ $u == +([0-9])[.,][0-9][0-9][0-9]* ]]; then
      printf -v "$1" '%s' "$((10#${u%[.,]*} * 1000 + 10#${f:0:3}))" && return
    fi
    ;;
  esac
  printf -v "$1" '?'
}
tstart='?'
if [ -n "${REFUSALS_TIMINGS:-}" ]; then tnow tstart; fi
# Schema v3 rows (below) only when REFUSALS_TIMINGS is set AND REFUSALS_TIMINGS_SCHEMA is exactly 3; else v2, unchanged.
tv3=0
if [ -n "${REFUSALS_TIMINGS:-}" ] && [ "${REFUSALS_TIMINGS_SCHEMA:-}" = 3 ]; then tv3=1; fi

# ── the corpus source ──
# Every arm reads the corpus flake by the rule every other plane of this checkout uses: the
# evaluator's own CLI resolution of the root (`git+file:`, with `shallow=1` on a shallow clone;
# `path:` with no `.git`), made once here and substituted for each arm's `getFlake (toString ./.)`.
# That string alone parses to `path:`, which copies the whole directory, `.git` and untracked files
# included, once per arm. The ref carries no `rev`, so it reads the working tree, never HEAD: dirty
# and staged edits are read, untracked and ignored files are not. The tree is read again per process
# arm, so it must not be edited mid-run. No arm runs against a source that did not resolve.
srcrc=0
nix flake metadata --json --no-update-lock-file "$root" >"$tmpdir/source.json" 2>"$tmpdir/source.err" || srcrc=$?
if [ "$srcrc" -ne 0 ]; then
  echo "FAIL engine: could not resolve the corpus flake (nix flake metadata exit $srcrc) -- no arm is evaluated"
  cat "$tmpdir/source.err"
  exit 1
fi
src="$(jq -r '.resolvedUrl // ""' "$tmpdir/source.json")" || src=""
case "$src" in
*'"'* | *\\* | *'${'*) src="" ;; # it is spliced into a Nix string below
git+file:/* | path:/*) ;;
*) src="" ;;
esac
if [ -z "$src" ]; then
  echo "FAIL engine: the corpus flake did not resolve to a git+file: or path: reference -- no arm is evaluated"
  cat "$tmpdir/source.err"
  exit 1
fi
# The evaluator's own warnings (a dirty tree's among them) are passed on, not hidden. The line below
# names the source's kind only, never its path.
cat "$tmpdir/source.err" >&2
case "$src" in *[?\&]shallow=1*) shallow=1 ;; *) shallow=0 ;; esac
echo "source: ${src%%:*} shallow=$shallow"
getsrc="builtins.getFlake \"$src\""

nej=() proc=()
if [ "$engine" = nej ]; then
  # An arm reaches the one run by two rewrites of its text: the flake it reads becomes one binding
  # shared by every arm, and its one other relative path literal, `./aspect-cnf.nix`, becomes
  # absolute (the jobs file lives in `$tmpdir`, so a relative literal would resolve there). Any arm
  # still carrying a relative path after that runs as a process instead of reading a wrong file.
  case "$root" in
  *[!A-Za-z0-9._/+-]*)
    echo "FAIL engine: the repository path '$root' cannot be a Nix path literal; set REFUSALS_ENGINE=process"
    exit 1
    ;;
  esac
  {
    echo "let"
    echo "  __refusalsFlake = $getsrc;"
    # nix-eval-jobs reports derivations only, and drops any other value from its stream without a
    # word, so each arm is carried on a derivation it never instantiates. \"\${v}\" is the coercion
    # `nix eval --raw` applies.
    echo '  __refusalsArm = v: derivation { name = "refusal-arm"; system = builtins.currentSystem; builder = "/bin/sh"; } // { refusalValue = "${v}"; };'
    echo "in {"
    for i in "${!exprs[@]}"; do
      if [ -n "${arm_opts[$i]}" ]; then
        proc+=("$i")
        continue
      fi
      e="${exprs[$i]//builtins.getFlake (toString .\/.)/__refusalsFlake}"
      e="${e//.\/aspect-cnf.nix/$root/aspect-cnf.nix}"
      if printf '%s' "$e" | grep -qE '(^|[^A-Za-z0-9._/~+-])\.\.?/'; then
        proc+=("$i")
        continue
      fi
      nej+=("$i")
      printf '  arm%s = __refusalsArm (\n%s\n);\n' "$i" "$e"
    done
    echo "}"
  } >"$tmpdir/jobs.nix"
else
  proc=("${!exprs[@]}")
fi

if [ "${#nej[@]}" -gt 0 ]; then
  # den v1's evaluator-death rule: a non-zero nix-eval-jobs exit is a dead evaluator, not a set of
  # verdicts, and whatever it did reach is never tallied.
  nejrc=0
  nej_t0='?' nej_t1='?'
  if [ -n "${REFUSALS_TIMINGS:-}" ]; then tnow nej_t0; fi
  nix-eval-jobs --impure --no-instantiate --workers "$workers" --max-memory-size 2048 \
    --apply 'd: { v = d.refusalValue; }' "$tmpdir/jobs.nix" \
    >"$tmpdir/jobs.json" 2>"$tmpdir/jobs.err" || nejrc=$?
  if [ -n "${REFUSALS_TIMINGS:-}" ]; then tnow nej_t1; fi
  if [ "$nejrc" -ne 0 ]; then
    echo "FAIL engine: EVALUATOR FAILED (nix-eval-jobs exit $nejrc) -- no arm is tallied"
    # An arm that aborts past `catch` (a stack overflow) is `fatal` and takes the run's exit with
    # it. No row does today; one that must is run with REFUSALS_ENGINE=process.
    jq -r 'select(.fatal == true) | .attr' "$tmpdir/jobs.json" | while read -r attr; do
      echo "  fatal arm: ${labels[${attr#arm}]:-$attr}"
    done
    cat "$tmpdir/jobs.err"
    exit "$nejrc"
  fi
  # One record per arm: attr, exit, stdout, error. An error is `nix eval`'s exit 1; a record with
  # neither an error nor a value is exit 2, which no arm wants.
  jqrc=0
  jq --raw-output0 '.attr,
      (if .error != null then "1" elif (.extraValue.v | type) == "string" then "0" else "2" end),
      (.extraValue.v // ""),
      (.error // "nix-eval-jobs returned neither an error nor a value")' \
    "$tmpdir/jobs.json" >"$tmpdir/jobs.split" || jqrc=$?
  if [ "$jqrc" -ne 0 ]; then
    echo "FAIL engine: could not read nix-eval-jobs' output (jq exit $jqrc)"
    exit 1
  fi
  while IFS= read -r -d '' attr && IFS= read -r -d '' ec && IFS= read -r -d '' out && IFS= read -r -d '' err; do
    i="${attr#arm}"
    printf '%s' "$ec" >"$tmpdir/arm$i.ec"
    printf '%s' "$out" >"$tmpdir/arm$i.out"
    if [ "$ec" = 0 ]; then : >"${errfiles[$i]}"; else printf '%s\n' "$err" >"${errfiles[$i]}"; fi
  done <"$tmpdir/jobs.split"
fi

for i in "${proc[@]}"; do
  while [ "$(jobs -rp | wc -l)" -ge "$workers" ]; do wait -n; done
  (
    ec=0
    if [ -n "${REFUSALS_TIMINGS:-}" ]; then tnow t0; fi
    # shellcheck disable=SC2086 -- the options are a space-joined word list, split on purpose
    nix eval ${arm_opts[$i]} --impure --raw --expr "${exprs[$i]//"builtins.getFlake (toString ./.)"/"$getsrc"}" >"$tmpdir/arm$i.out" 2>"${errfiles[$i]}" || ec=$?
    # REFUSALS_TIMINGS only: the arm's start and end, read back after every verdict. A failed write is a `?`.
    if [ -n "${REFUSALS_TIMINGS:-}" ]; then tnow t1 && { echo "$t0 $t1" >"$tmpdir/arm$i.t"; } 2>/dev/null; fi
    echo "$ec" >"$tmpdir/arm$i.ec"
  ) &
done
wait

for i in "${!labels[@]}"; do verdict "$i"; done
echo "rows: ${#rowfiles[@]} row files sourced from ci/refusals/ (${#labels[@]} arms: ${#nej[@]} through nix-eval-jobs, ${#proc[@]} as processes, $workers at a time)"

# The control below reads rows' stderr by file; `grep` on a file that was never written exits 2,
# which `if grep -q` reads as "no leak". Refuse that instead of passing it.
for errfile in binding-relatum-minted-in-the-same-pass policy-relatum-not-in-frozen gen-aspectcnf-absent edge-decls-id-not-a-declared-member c7s-planted-cycle c7s-door node-declared-in-both-registries den-hoag-i546ns-thunk-authorization-guards thunkbindings-is-null spawned-key-colliding-with-an-already-registered-nodes-id attrs-as-a-nullary-container-strategy attrset-definition-the-fold-consumes kind-declaration-key-no-reader-consumes collection-name-colliding-with-gen-schemas-own-vocabulary declaration-only-read-of-a-module-with-a-surplus-key foreign-types-check-before-gen-merges-fold hand-written-attrset-where-a-gen-schema-kind-value-belongs same-minted-kind-builds-a-context-that-answers sealed-only-kind-collision kind-is-keyed-by-its-minted-identity kindfor-returning-the-kind-value-answers entity-of-a-sealed-only-kind-collision product-coordinate-of-a-sealed-only-kind-collision; do
  if [ ! -f "$tmpdir/$errfile-red.err" ]; then
    echo "FAIL control: $errfile's planted stderr was never written -- the row it names did not run"
    fail=1
  fi
done

# ── control: the per-row grep must DISCRIMINATE, not just match anything red. Row 2's refusal
# must not appear in row 1's, and row 1's must not appear in row 2's -- if either did, the check
# function above would pass a mismatched row/message pairing and the by-name half would be
# measuring nothing. Extended to rows 10/11: both gate the same construct through the same door prefix
# (`gen-view.boundedWellDefinedSchedule:`), so this is the pair most likely to cross-match by
# accident -- row 10 refuses a cyclic component, row 11 refuses a non-minted attrset, and
# neither message may appear in the other's stderr. Extended again to row 14 against row 5, its
# message-distant sibling: both rows are about the DELIVERY TARGET SET (row 5 the projection's
# missing category source, row 14 a collision in the view it selects over) while their refusals
# come from different libraries and share no token, so a leak either way would mean the by-name
# half is matching the area rather than the message. Extended once more to rows 20/21, which are the
# rows 10/11 case in gen-bind: both refuse the SAME `close` call through the same `gen-bind:` door,
# differing only in which guard fires, so they are the pair most able to cross-match by accident.
# Extended a final time to rows 28/29, which are that case in gen-schema: both are kind-plane
# refusals reached through `mkSchemaOption` on the same `thimble` fixture, both open with
# `gen-schema:`, and both are about a NAME the library does not admit -- row 28 a declaration key no
# reader consumes, row 29 a collection key colliding with the library's own vocabulary. They are the
# pair most able to cross-match by accident, and neither message may appear in the other's stderr.
# Extended to rows 35/36: both are gen-merge refusals of one `spool` module behind the same `gen-merge:`
# prefix, row 35 a key the reader does not admit and row 36 a value the foreign type does not admit.
# Extended to rows 75/76, the rows 10/11 case at gen-select's two kind-admission doors: the two
# refusals share every token but the site naming itself, so a leak either way would mean the by-name
# half is matching the library rather than the door.
# Extended to `kindfor-returning-the-kind-value-answers` against `same-minted-kind-builds-a-context-that-answers`: both refuse at `adapters.registry.mkContext`, `same-minted-kind-builds-a-context-that-answers` a `kind`
# argument with no mark and `kindfor-returning-the-kind-value-answers` a `kindFor` returning a kind NAME, so they are the pair most able to
# cross-match by accident at that door; and `kind-is-keyed-by-its-minted-identity` against `kindfor-returning-the-kind-value-answers`, the two kind-NAME refusals, one at
# the matcher and one at the adapter. Extended to `entity-of-a-sealed-only-kind-collision` against `sealed-only-kind-collision`: the same `selvage` pair and
# the same sealed-collision sentence, refused at gen-select's `selectorEq` (`entity-of-a-sealed-only-kind-collision`) and at gen-schema's
# `kindEq` (`sealed-only-kind-collision`), so only the door prefix tells them apart and a leak either way would mean the
# by-name half is matching the sentence rather than the site. Extended to `product-coordinate-of-a-sealed-only-kind-collision` against `entity-of-a-sealed-only-kind-collision`: the same
# `selvage` pair and the same sentence again, refused at `selectorEq` on two `entity` selectors
# (`entity-of-a-sealed-only-kind-collision`) and on two `adapters.product.coord` selectors (`product-coordinate-of-a-sealed-only-kind-collision`), so only the parenthesised site tells
# them apart.
if grep -qF "unresolved relatum 'pewter'" "$tmpdir/policy-relatum-not-in-frozen-red.err"; then
  echo "FAIL control: binding-relatum-minted-in-the-same-pass's message leaked into policy-relatum-not-in-frozen's refusal"
  fail=1
elif grep -qF "not in the frozen set" "$tmpdir/binding-relatum-minted-in-the-same-pass-red.err"; then
  echo "FAIL control: policy-relatum-not-in-frozen's message leaked into binding-relatum-minted-in-the-same-pass's refusal"
  fail=1
elif grep -qF "received an attrset that" "$tmpdir/c7s-planted-cycle-red.err"; then
  echo "FAIL control: c7s-door's message leaked into c7s-planted-cycle's refusal"
  fail=1
elif grep -qF "cyclic component" "$tmpdir/c7s-door-red.err"; then
  echo "FAIL control: c7s-planted-cycle's message leaked into c7s-door's refusal"
  fail=1
elif grep -qF "no category source" "$tmpdir/node-declared-in-both-registries-red.err"; then
  echo "FAIL control: gen-aspectcnf-absent's message leaked into node-declared-in-both-registries's refusal"
  fail=1
elif grep -qF "has conflicting definitions" "$tmpdir/gen-aspectcnf-absent-red.err"; then
  echo "FAIL control: node-declared-in-both-registries's message leaked into gen-aspectcnf-absent's refusal"
  fail=1
elif grep -qF "thunk-bindings-unmatched" "$tmpdir/thunkbindings-is-null-red.err"; then
  echo "FAIL control: den-hoag-i546ns-thunk-authorization-guards's message leaked into thunkbindings-is-null's refusal"
  fail=1
elif grep -qF "adapter-malformed" "$tmpdir/den-hoag-i546ns-thunk-authorization-guards-red.err"; then
  echo "FAIL control: thunkbindings-is-null's message leaked into den-hoag-i546ns-thunk-authorization-guards's refusal"
  fail=1
elif grep -qF "already a registered node's id" "$tmpdir/thunkbindings-is-null-red.err"; then
  echo "FAIL control: spawned-key-colliding-with-an-already-registered-nodes-id's message leaked into thunkbindings-is-null's refusal"
  fail=1
elif grep -qF "adapter-malformed" "$tmpdir/spawned-key-colliding-with-an-already-registered-nodes-id-red.err"; then
  echo "FAIL control: thunkbindings-is-null's message leaked into spawned-key-colliding-with-an-already-registered-nodes-id's refusal"
  fail=1
elif grep -qF "cannot consume" "$tmpdir/attrs-as-a-nullary-container-strategy-red.err"; then
  echo "FAIL control: attrset-definition-the-fold-consumes's message leaked into attrs-as-a-nullary-container-strategy's refusal"
  fail=1
elif grep -qF "to different values" "$tmpdir/attrset-definition-the-fold-consumes-red.err"; then
  echo "FAIL control: attrs-as-a-nullary-container-strategy's message leaked into attrset-definition-the-fold-consumes's refusal"
  fail=1
elif grep -qF "is reserved — cannot be used as a collection key" "$tmpdir/kind-declaration-key-no-reader-consumes-red.err"; then
  echo "FAIL control: collection-name-colliding-with-gen-schemas-own-vocabulary's message leaked into kind-declaration-key-no-reader-consumes's refusal"
  fail=1
elif grep -qF "unrecognised declaration key" "$tmpdir/collection-name-colliding-with-gen-schemas-own-vocabulary-red.err"; then
  echo "FAIL control: kind-declaration-key-no-reader-consumes's message leaked into collection-name-colliding-with-gen-schemas-own-vocabulary's refusal"
  fail=1
elif grep -qF "is not of type" "$tmpdir/declaration-only-read-of-a-module-with-a-surplus-key-red.err"; then
  echo "FAIL control: foreign-types-check-before-gen-merges-fold's message leaked into declaration-only-read-of-a-module-with-a-surplus-key's refusal"
  fail=1
elif grep -qF "has an unsupported attribute" "$tmpdir/foreign-types-check-before-gen-merges-fold-red.err"; then
  echo "FAIL control: declaration-only-read-of-a-module-with-a-surplus-key's message leaked into foreign-types-check-before-gen-merges-fold's refusal"
  fail=1
elif grep -qF "adapters.registry.mkContext" "$tmpdir/hand-written-attrset-where-a-gen-schema-kind-value-belongs-red.err"; then
  echo "FAIL control: same-minted-kind-builds-a-context-that-answers's message leaked into hand-written-attrset-where-a-gen-schema-kind-value-belongs's refusal"
  fail=1
elif grep -qF "sel.kind expects" "$tmpdir/same-minted-kind-builds-a-context-that-answers-red.err"; then
  echo "FAIL control: hand-written-attrset-where-a-gen-schema-kind-value-belongs's message leaked into same-minted-kind-builds-a-context-that-answers's refusal"
  fail=1
elif grep -qF 'returned the kind name' "$tmpdir/same-minted-kind-builds-a-context-that-answers-red.err"; then
  echo "FAIL control: kindfor-returning-the-kind-value-answers's message leaked into same-minted-kind-builds-a-context-that-answers's refusal"
  fail=1
elif grep -qF '`kind` expects a gen-schema kind value' "$tmpdir/kindfor-returning-the-kind-value-answers-red.err"; then
  echo "FAIL control: same-minted-kind-builds-a-context-that-answers's message leaked into kindfor-returning-the-kind-value-answers's refusal"
  fail=1
elif grep -qF 'returned the kind name' "$tmpdir/kind-is-keyed-by-its-minted-identity-red.err"; then
  echo "FAIL control: kindfor-returning-the-kind-value-answers's message leaked into kind-is-keyed-by-its-minted-identity's refusal"
  fail=1
elif grep -qF 'sel.kind matched against a projection' "$tmpdir/kindfor-returning-the-kind-value-answers-red.err"; then
  echo "FAIL control: kind-is-keyed-by-its-minted-identity's message leaked into kindfor-returning-the-kind-value-answers's refusal"
  fail=1
elif grep -qF 'gen-select: selectorEq:' "$tmpdir/sealed-only-kind-collision-red.err"; then
  echo "FAIL control: entity-of-a-sealed-only-kind-collision's message leaked into sealed-only-kind-collision's refusal"
  fail=1
elif grep -qF 'gen-schema: kindEq:' "$tmpdir/entity-of-a-sealed-only-kind-collision-red.err"; then
  echo "FAIL control: sealed-only-kind-collision's message leaked into entity-of-a-sealed-only-kind-collision's refusal"
  fail=1
elif grep -qF 'gen-select: selectorEq (adapters.product.coord):' "$tmpdir/entity-of-a-sealed-only-kind-collision-red.err"; then
  echo "FAIL control: product-coordinate-of-a-sealed-only-kind-collision's message leaked into entity-of-a-sealed-only-kind-collision's refusal"
  fail=1
elif grep -qF 'gen-select: selectorEq:' "$tmpdir/product-coordinate-of-a-sealed-only-kind-collision-red.err"; then
  echo "FAIL control: entity-of-a-sealed-only-kind-collision's message leaked into product-coordinate-of-a-sealed-only-kind-collision's refusal"
  fail=1
else
  echo "ok   control (binding-relatum-minted-in-the-same-pass/policy-relatum-not-in-frozen, c7s-planted-cycle/c7s-door, gen-aspectcnf-absent/node-declared-in-both-registries, den-hoag-i546ns-thunk-authorization-guards/thunkbindings-is-null, attrs-as-a-nullary-container-strategy/attrset-definition-the-fold-consumes, kind-declaration-key-no-reader-consumes/collection-name-colliding-with-gen-schemas-own-vocabulary, declaration-only-read-of-a-module-with-a-surplus-key/foreign-types-check-before-gen-merges-fold, hand-written-attrset-where-a-gen-schema-kind-value-belongs/same-minted-kind-builds-a-context-that-answers, same-minted-kind-builds-a-context-that-answers/kindfor-returning-the-kind-value-answers, kind-is-keyed-by-its-minted-identity/kindfor-returning-the-kind-value-answers, sealed-only-kind-collision/entity-of-a-sealed-only-kind-collision and entity-of-a-sealed-only-kind-collision/product-coordinate-of-a-sealed-only-kind-collision refusals do not cross-match)"
fi

# ── control: grammar-l5-renamed-node-kinds' cnf refusal is the door's PLAIN unknown-option text. The row's
# required substring holds the text; this holds that it does not say "retired" (no retired-key entry, den-hoag-ufv7b).
if [ ! -f "$tmpdir/grammar-l5-renamed-node-kinds-red.err" ]; then
  echo "FAIL control: grammar-l5-renamed-node-kinds's planted stderr was never written -- the row did not run"
  fail=1
elif grep -qiF 'retired' "$tmpdir/grammar-l5-renamed-node-kinds-red.err"; then
  echo "FAIL control: grammar-l5-renamed-node-kinds's cnf refusal says 'retired': the old field is a plain unknown option, never a tombstone"
  fail=1
else
  echo "ok   control (grammar-l5-renamed-node-kinds' cnf refusal does not say 'retired')"
fi

# ── opt-in timings (REFUSALS_TIMINGS=<file>): one bounded row per process arm and one `i=all ph=nej` row for the
# whole nix-eval-jobs run, appended after every verdict and the control, so no comparison above reads them:
#   v2 i=<index> ph=<process|nej> t0=<ms from the run's start> ms=<elapsed> rc=<exit>
#      fetch-lock=<n> store-lock=<n> gc-lock=<n> db-busy=<n> unknown=<n> wait-ms=? clk=<mono|wall|none>
# The classes are COUNTS of the arm's stderr lines Nix 2.35.6 prints when a wait begins (src/libfetchers/fetchers.cc
# "waiting for another Nix process to finish fetching input"; src/libstore/local-store.cc "waiting for the big Nix
# store lock" and "waiting for exclusive access to the Nix store", build/derivation-building-goal.cc and profiles.cc
# "waiting for lock on"; gc.cc and local-store.cc "waiting for the big garbage collector lock"; sqlite.cc "SQLite
# database '…' is busy", warned at most once per 10 s of retries); `unknown` is any other line saying "waiting".
# `wait-ms` is the time, kept apart from the counts, and is `?`: Nix prints no line when a wait ends. Numbers and
# fixed words only: no ref, path, message, env or label. A value that could not be read is `?`, never 0. All of it
# runs in a subshell whose stdout is the file, so a failure here can move neither stdout, nor `fail`, nor the exit:
# it degrades to one stderr marker. Unset, nothing here runs and the output is the script's without it.
# Under REFUSALS_TIMINGS_SCHEMA=3 the row is `v3`: the v2 row's keys, then five more line counts and the run's origin,
#   … clk=<mono|wall|none> copy-from=<n> unpack=<n> fetch-input=<n> download=<n> sqlite=<n> org=<ms|?>
# `org` is the run's start on the row's clock (t0 is an offset from it). Each line is counted once, by the first match: the
# five v2 classes first, then "copying path '…' from '…'" (all three families, at the arms' info level), "unpacking '…'
# into the …" (Nix's Git cache, Determinate's tarball cache), "fetching <type> input '…'" (Lix; its unlocked root prints
# one per arm), "downloading '…'" (a talkative-level line, so a no-signal control), and any other line naming SQLite or a
# .sqlite path. Counts only, as for v2.
if [ -n "${REFUSALS_TIMINGS:-}" ]; then
  if ! { : >>"$REFUSALS_TIMINGS"; } 2>/dev/null; then
    echo "refusal timings: UNWRITTEN -- the timings file cannot be appended to; no row written, verdicts unaffected" >&2
  else
    trc=0
    (
      tc0='?'
      if [ "$tv3" = 1 ]; then tnow tc0; fi
      rows=0 waits=0 waited=0 unread=0 sl=0 gl=0 db=0 uk=0 cf=0 up=0 fin=0 dl=0 sq=0
      # ONE grep over every readable stderr file, so only the lines saying "waiting" or "is busy" reach the classifier. Its
      # exit 2 is an unmeasured classification, every class `?`; exit 1 is a measured zero.
      declare -A n_fl n_sl n_gl n_db n_uk n_cf n_up n_fi n_dl n_sq
      files=()
      if [ "${#nej[@]}" -gt 0 ] && [ -r "$tmpdir/jobs.err" ]; then files+=("$tmpdir/jobs.err"); fi
      for i in "${proc[@]}"; do if [ -r "${errfiles[$i]}" ]; then files+=("${errfiles[$i]}"); fi; done
      grc=1
      if [ "${#files[@]}" -gt 0 ]; then
        grc=0
        v3pre=()
        if [ "$tv3" = 1 ]; then v3pre=(-e SQLite -e .sqlite -e "copying path '" -e "downloading '" -e "unpacking '" -e "fetching "); fi
        grep -HZF -e waiting -e Waiting -e "' is busy" "${v3pre[@]}" -- "${files[@]}" >"$tmpdir/waits" 2>/dev/null || grc=$?
      fi
      if [ "$grc" -le 1 ] && [ -s "$tmpdir/waits" ]; then
        while IFS= read -r -d '' f && IFS= read -r ln; do
          case "$ln" in
          *'waiting for another Nix process to finish fetching input'*) n_fl[$f]=$((${n_fl[$f]:-0} + 1)) ;;
          *'waiting for the big garbage collector lock'*) n_gl[$f]=$((${n_gl[$f]:-0} + 1)) ;;
          *'waiting for the big Nix store lock'* | *'waiting for exclusive access to the Nix store'* | *'waiting for lock on '*) n_sl[$f]=$((${n_sl[$f]:-0} + 1)) ;;
          *'SQLite database '*' is busy'*) n_db[$f]=$((${n_db[$f]:-0} + 1)) ;;
          *[Ww]aiting*) n_uk[$f]=$((${n_uk[$f]:-0} + 1)) ;;
          *)
            if [ "$tv3" = 1 ]; then
              case "$ln" in
              *"copying path '"*"' from '"*) n_cf[$f]=$((${n_cf[$f]:-0} + 1)) ;;
              *"unpacking '"*"' into the "*) n_up[$f]=$((${n_up[$f]:-0} + 1)) ;;
              *"fetching "*" input '"*) n_fi[$f]=$((${n_fi[$f]:-0} + 1)) ;;
              *"downloading '"*) n_dl[$f]=$((${n_dl[$f]:-0} + 1)) ;;
              *SQLite* | *.sqlite*) n_sq[$f]=$((${n_sq[$f]:-0} + 1)) ;;
              esac
            fi
            ;;
          esac
        done <"$tmpdir/waits"
      fi
      row() { # $1 index, $2 phase, $3 start ms, $4 end ms, $5 rc, $6 the stderr file its waits are counted in
        local off='?' ms='?' rc="$5" c_fl='?' c_sl='?' c_gl='?' c_db='?' c_uk='?' c_cf='?' c_up='?' c_fi='?' c_dl='?' c_sq='?'
        case "$tstart$3$4" in *'?'*) ;; *) off=$(($3 - tstart)) ms=$(($4 - $3)) ;; esac
        [[ $rc =~ ^[0-9]{1,3}$ ]] || rc='?'
        if [ "$grc" -le 1 ] && [ -r "$6" ]; then
          c_fl="${n_fl[$6]:-0}" c_sl="${n_sl[$6]:-0}" c_gl="${n_gl[$6]:-0}" c_db="${n_db[$6]:-0}" c_uk="${n_uk[$6]:-0}"
          c_cf="${n_cf[$6]:-0}" c_up="${n_up[$6]:-0}" c_fi="${n_fi[$6]:-0}" c_dl="${n_dl[$6]:-0}" c_sq="${n_sq[$6]:-0}"
        fi
        if [ "$tv3" = 1 ]; then
          echo "v3 i=$1 ph=$2 t0=$off ms=$ms rc=$rc fetch-lock=$c_fl store-lock=$c_sl gc-lock=$c_gl db-busy=$c_db unknown=$c_uk wait-ms=? clk=$tclk copy-from=$c_cf unpack=$c_up fetch-input=$c_fi download=$c_dl sqlite=$c_sq org=$tstart" 2>/dev/null || exit 74
          if [ "$c_cf" != '?' ]; then cf=$((cf + c_cf)) up=$((up + c_up)) fin=$((fin + c_fi)) dl=$((dl + c_dl)) sq=$((sq + c_sq)); fi
        else
          echo "v2 i=$1 ph=$2 t0=$off ms=$ms rc=$rc fetch-lock=$c_fl store-lock=$c_sl gc-lock=$c_gl db-busy=$c_db unknown=$c_uk wait-ms=? clk=$tclk" 2>/dev/null || exit 74 # a write that failed ends the rows, one marker below
        fi
        rows=$((rows + 1))
        if [ "$c_fl" = '?' ] || [ "$ms" = '?' ]; then unread=$((unread + 1)); fi
        if [ "$c_fl" != '?' ]; then
          [ "$c_fl" -gt 0 ] && waits=$((waits + c_fl)) waited=$((waited + 1))
          sl=$((sl + c_sl)) gl=$((gl + c_gl)) db=$((db + c_db)) uk=$((uk + c_uk))
        fi
        return 0
      }
      if [ "${#nej[@]}" -gt 0 ]; then row all nej "$nej_t0" "$nej_t1" "$nejrc" "$tmpdir/jobs.err"; fi
      for i in "${proc[@]}"; do
        t0='?' t1='?' ec='?'
        { read -r t0 t1 <"$tmpdir/arm$i.t"; } 2>/dev/null
        { read -r ec <"$tmpdir/arm$i.ec"; } 2>/dev/null
        row "$i" process "${t0:-?}" "${t1:-?}" "${ec:-?}" "${errfiles[$i]}"
      done
      if [ "$tv3" = 1 ]; then
        tc1='?' tcm='?'
        tnow tc1
        case "$tc0$tc1" in *'?'*) ;; *) tcm=$((tc1 - tc0)) ;; esac
        echo "refusal timings: $rows rows appended (clock $tclk), $waits fetch-lock waits in $waited of them, store-lock $sl, gc-lock $gl, db-busy $db, unknown $uk, $unread unreadable, copy-from $cf, unpack $up, fetch-input $fin, download $dl, sqlite $sq, classified in $tcm ms" >&2
      else
        echo "refusal timings: $rows rows appended (clock $tclk), $waits fetch-lock waits in $waited of them, store-lock $sl, gc-lock $gl, db-busy $db, unknown $uk, $unread unreadable" >&2
      fi
    ) >>"$REFUSALS_TIMINGS" || trc=$?
    if [ "$trc" -ne 0 ]; then
      echo "refusal timings: INCOMPLETE (exit $trc) -- rows before the failure are kept, verdicts unaffected" >&2
    fi
  fi
fi

exit $fail
