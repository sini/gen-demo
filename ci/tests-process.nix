{ ... }:
{
  perSystem = { pkgs, ... }: {
    apps.tests-process.program = pkgs.writeShellScriptBin "tests-process" ''
      export PATH=${
        pkgs.lib.makeBinPath [
          pkgs.coreutils
          pkgs.gnugrep
        ]
      }:$PATH
      cd "$FLAKE_ROOT" || exit 2
      source ${./membership-process.sh}
    '';
  };
}
