{
  inputs = {
    gen-harness.url = "github:sini/gen-harness";
    # nixpkgs is the CI runner's dependency (test harness + treefmt) and supplies the `lib` the
    # one test module uses. It is deliberately NOT `follows`-ed onto the root flake's `nixpkgs`: the
    # instrument that measures the corpus must not move with the thing it measures.
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
  };

  outputs =
    inputs@{ gen-harness, ... }:
    gen-harness.lib.mkCi {
      inherit inputs;
      name = "gen-demo";
      testModules = ./tests;
      # `ci/refusals/` (the row files) is read by `tests/refusals-pairing.nix`, so it is declared: the
      # guard's subject is the bytes the evaluator sees, and an untracked row would give the cell a
      # different set of files from the one the commit carries. `refusals.sh` is the driver that
      # sources them, declared beside them. `worktree-precommit-check.sh` is declared for
      # the same reason: it is the artefact the `worktree-check` command executes, so the evaluator
      # must reach the committed bytes rather than whatever the working tree happens to hold.
      #
      # The ROOT flake's inputs are declared too, because `refusals` evaluates that flake and so reads
      # them: `cells/`, `constructs/`, `fixtures/` (read by cells), `gen-modules/`, `aspect-cnf.nix`,
      # `index/` and `README.md` (the `construct-index` cell) and the flake itself. An untracked cell is absent
      # from every `nix flake check`, so without these a failing one reads green under every command.
      readRoots = [
        ./membership-process.sh
        ./refusals
        ./refusals.sh
        ./worktree-precommit-check.sh
        ./evaluator-interface.py
        ../cells
        ../constructs
        ../fixtures
        ../gen-modules
        ../aspect-cnf.nix
        ../index
        ../README.md
        ../flake.nix
        ../flake.lock
      ];
      extraModules = [
        ./tests-process.nix
        # gen-demo is the ACCEPTANCE CORPUS, not an ecosystem library: it is absent from the
        # register roster (`gen/lib/mkGenLibs.nix`) and unreferenced by the hub, so no capability
        # sheet is owed. Recorded as a declaration rather than left silent, so the absence reads
        # as a decision (owner, 2026-09-14).
        { gen.ci.agentsMd.sheet = "not-owed"; }
        # Nor a root library surface: there is no root `default.nix` for `checks.root-surface` to apply.
        { gen.ci.rootSurface.entry = "not-owed"; }

        # The corpus-specific half of the command surface. gen-harness supplies `ci`, `relock`,
        # `fmt` and `repl`; a consuming module adds what only it needs, which is the pattern the
        # hub's own `ci/flake.nix` follows. The first three below are `den-hoag-g87v` term 2's
        # contract — the two lock arms and the one built target — written where a shared instrument
        # can reach them instead of in a justfile nothing schedules. Term 2 names no relock: bumping
        # the hub pin is `relock gen`, the shipped command, and a local declaration of a name mkCi
        # already ships collides in buildEnv rather than overriding it.
        {
          perSystem =
            { pkgs, ... }:
            {
              # `refusals`' engine (`ci/refusals.sh`): one nix-eval-jobs run over every arm, its JSON
              # read by jq.
              devshells.default.packages = [
                pkgs.nix-eval-jobs
                pkgs.jq
              ];
              devshells.default.commands = [
                # ★ BOTH ARMS RUN BOTH PLANES, and that is the whole of den-hoag-dq6mw. This
                # repository carries TWO check planes — the root flake's corpus cells (`cells/`) and
                # `./ci`'s six harness cells — and `nix flake check` names only the one its argument
                # points at. Driven at `b1843a5`, one tree one run: with the nix-unit pairing cell
                # seeded red, root `nix flake check` returned rc 0 and printed "all checks passed!"
                # while `nix flake check ./ci` returned rc 1. So a command that ran the root form
                # alone produced a green that ranged over a population it never touched, and
                # "check-lock is green" read as suite cover when it was not.
                #
                # The remedy is the DOMAIN, not the name: a rename would only make the misreading
                # harder, and would still leave a person able to run one command and quote it for
                # both planes. Each arm runs both forms, reports both exit codes, and exits non-zero
                # if either did — so its green is the thing anyone would take it for.
                #
                # ★ `|| rc=$?` AND NOT `cmd; rc=$?`, because numtide devshell emits `set -euo
                # pipefail` at the head of every command script. Measured on the built wrapper at
                # `/nix/store/54wppsanda76vcy4v1x7dz5sr6m2pvh6-check-lock/bin/check-lock`: the
                # `cmd; rc=$?` spelling of this same body ran the root plane, then exited the instant
                # the `./ci` plane reded and printed no summary line at all — so a root failure would
                # have suppressed the second plane entirely, which is this row's own defect one level
                # down. A command on the left of `||` is exempt from errexit; that is the whole
                # reason for the spelling. (gen-harness's `ci` command carries a comment asserting
                # these scripts are NOT under `set -e` — the code there is unaffected, but the stated
                # ground is wrong, and believing it is what produced the first spelling.)
                {
                  name = "check-lock";
                  help = "ARM 1 - both planes, FULL BUILD, against the committed flake.lock, the last-green pin. CI's own 'ARM 1' step (.github/workflows/ci.yml) runs eval-only over the root plane alone — a CI green does not cover everything this command does.";
                  command = ''
                    cd "$FLAKE_ROOT" || exit
                    root=0; nix flake check --keep-going || root=$?
                    plane=0; nix flake check ./ci --keep-going || plane=$?
                    echo "check-lock: root=$root ci=$plane"
                    [ "$root" -eq 0 ] && [ "$plane" -eq 0 ]
                  '';
                }
                {
                  name = "check-hub-main";
                  help = "ARM 2 - both planes, the corpus against the hub's current main, so a hub landing that breaks it reads red before the relock";
                  command = ''
                    cd "$FLAKE_ROOT" || exit
                    hub=0; nix flake check --refresh --override-input gen github:sini/gen --keep-going || hub=$?
                    # NO override on this line, deliberately: the harness plane declares `gen-harness`
                    # and `nixpkgs` and no `gen` at all, so it does not move with the hub. Measured at
                    # `b1843a5`: `nix flake check ./ci --override-input gen github:sini/gen` warns
                    # "override for a non-existent input 'gen'" and exits 0 — inert, so carrying it
                    # would be noise that reads like coverage. `--refresh` is omitted for the same
                    # reason: there is no hub input here to refresh.
                    plane=0; nix flake check ./ci --keep-going || plane=$?
                    echo "check-hub-main: hub=$hub ci=$plane"
                    [ "$hub" -eq 0 ] && [ "$plane" -eq 0 ]
                  '';
                }
                {
                  name = "build-target";
                  help = "NOT a check - the full build of the one nixos target, on demand";
                  command = ''
                    cd "$FLAKE_ROOT" && nix build .#nixosConfigurations.pewter.config.system.build.toplevel
                  '';
                }
                {
                  name = "refusals";
                  help = "The T5 plane (ADR-0025) - every enforcer planted and unplanted, refused BY NAME";
                  command = ''
                    exec "$FLAKE_ROOT/ci/refusals.sh"
                  '';
                }
                {
                  name = "worktree-check";
                  help = "gen-harness stagedCommitHook's declaration - a linked worktree's commit is judged on its staged tree, unstaged bytes untouched";
                  command = ''
                    exec "$FLAKE_ROOT/ci/worktree-precommit-check.sh"
                  '';
                }
              ];
            };
        }

        # ★ THE COMMIT HOOK JUDGES THE CELLS A COMMIT TOUCHES IN THE ROOT PLANE.
        # The harness's `ci` hook collects `./ci`'s plane only, so a cell that aborts the root
        # `nix flake check` committed green. This hook evaluates, in one nix process, the root
        # `checks.<system>` of every added or modified `cells/<n>.nix` plus `construct-index` (which
        # any touched cell or `index/` entry, a deletion included, can move), forcing each `drvPath`:
        # the `--no-build` root plane restricted to those NAMES. It runs in the harness's staged-tree
        # export (cwd its root, HEAD the parent, index the staged tree), so the verdict is on the
        # bytes the commit records; a red cell is refused whether or not it was red at HEAD.
        #
        # `always_run`, because prek invokes no hook on a deletion-only commit, and a deleted cell or
        # index entry reds `construct-index`. The entry's own `git diff` is the filter: a commit that
        # touches neither directory runs one diff and no evaluation. `always_run` also puts the hook
        # in the harness's `wholeTree`, so the export is full: the cells read `flake.nix`,
        # `flake.lock`, `constructs/`, `fixtures/` and `aspect-cnf.nix`.
        #
        # NOT CAUGHT HERE, by direction (narrow, never a blanket root-plane run): an edit that reds a
        # cell without touching `cells/` or `index/` (`constructs/`, `fixtures/`, `gen-modules/`,
        # `aspect-cnf.nix`, `legacy-ids.nix`, `README.md`, which `construct-index` reads as its
        # table, or `flake.lock`). CI ARM 1 and `check-lock` stay their gate. The restriction is to
        # check names, not to files read: `construct-index` imports every cell.
        #
        # The evaluator is the committer's `nix` on PATH, as the root plane's own CI arm and
        # `check-lock` use; the memory cap is the harness's published one, the cap its own runners
        # exec. The cell-name rule `^[a-z0-9-]+$` is this hook's, not the corpus's (`nixFilesIn`
        # takes any stem): a name outside it is spliced into a Nix expression, so it is refused.
        {
          perSystem =
            { pkgs, system, ... }:
            let
              memoryCap = gen-harness.lib.memoryCap {
                inherit pkgs;
                name = "gen-demo";
              };
              cellsRoot = pkgs.writeShellApplication {
                name = "gen-demo-cells-root";
                text = ''
                  # An assignment, not a `< <(…)` loop, so a failing `git diff` exits non-zero
                  # (errexit) instead of reading as "nothing touched". A path git must quote fails
                  # the name rule below.
                  paths=$(git diff --cached --name-only --no-renames HEAD -- cells index)
                  if [ -z "$paths" ]; then
                    echo "cells-root: no cells/ or index/ file touched; no eval"
                    exit 0
                  fi
                  names=()
                  while IFS= read -r f; do
                    case $f in
                      \"*)
                        echo "cells-root: refused: git quotes the path $f; rename it" >&2
                        exit 1
                        ;;
                      cells/*/*) ;;
                      cells/*.nix)
                        [ -e "$f" ] || continue
                        n=''${f#cells/}
                        n=''${n%.nix}
                        [[ $n =~ ^[a-z0-9-]+$ ]] || {
                          echo "cells-root: refused: cell '$n' is outside this hook's name rule ^[a-z0-9-]+$ (the corpus takes any stem; rename the file)" >&2
                          exit 1
                        }
                        names+=("\"$n\"")
                        ;;
                    esac
                  done <<<"$paths"
                  names+=('"construct-index"')
                  echo "cells-root: evaluating ''${names[*]}"
                  exec "${memoryCap}" nix eval --no-update-lock-file --json ".#checks.${system}" \
                    --apply "cs: map (n: cs.\''${n}.drvPath) [ ''${names[*]} ]"
                '';
              };
            in
            {
              pre-commit.settings.hooks.cells-root = {
                enable = true;
                name = "cells-root";
                description = "Evaluate the root-plane checks of the cells/ and index/ files this commit touches";
                entry = "${cellsRoot}/bin/gen-demo-cells-root";
                always_run = true;
                pass_filenames = false;
                # prek prints a passing hook's output only when verbose: the evaluated names, or
                # the no-eval line, are the hook's account of what it judged.
                verbose = true;
              };
            };
        }
      ];
    };
}
