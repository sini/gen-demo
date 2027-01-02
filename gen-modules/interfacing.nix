# C113's split aspect. `corpus.nix` defines `interfacing` as an attrset that
# includes `selvage`; this file defines it a second time, as a `{ config, ... }:` module function,
# in a module of its own. The function is a definition of the aspect, merged with the attrset one, so
# a node listing `interfacing` receives both.
{ ... }:
{
  config.aspects.interfacing =
    { config, ... }:
    {
      nixos.environment.etc."gen-demo/interfacing".text = "interfacing";
    };
}
