{
  title = "a staged reader sees every declaration of a leaf-and-group option";
  what = "`a-staged-reader-sees-every-declaration-of-a-leaf-and-group`: one option `hem` declared by a nixpkgs `submodule` leaf and by a group `hem.gusset`, read at declaration time by a module whose own declaration is gen's, in both orders under `genMerge.evalModuleTree`, sees both sub-options as nixpkgs' `lib.evalModules` does, where it saw one declaring module's keys";
}
