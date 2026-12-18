{
  title = "a caller's config is where a missing argument is looked up";
  what = "`a-callers-config-is-where-a-missing-argument-is-looked-up`: a submodule handed its parent's `config` through `specialArgs` reads an argument nothing else supplies from that `config`'s `_module.args`, over a definition of its own and where the argument names an option, as nixpkgs' `lib.evalModules` does; an argument stated in `specialArgs` still wins";
}
