{
  title = "a nested submodule reads its type's instance lib";
  what = "`a-nested-submodule-reads-its-type-instance-lib`: a gen `submodule` built through one instantiation door and evaluated inside another door's evaluation serves its `{ lib, ... }:` modules its own door's `lib`, in its config and its docs, as nixpkgs' `submoduleWith` evaluates through its own `evalModules`; an option redeclared through two doors serves every declaration's modules the last declaration's `lib`, in module order; a type from the published engine, built with no `lib`, reads the host's; and a submodule typing the host's own `_module` leaf reads the host's `lib`, as nixpkgs does";
}
