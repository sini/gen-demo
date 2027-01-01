{ genMerge, lib }:
let
  type = genMerge.types.int // {
    merge =
      loc: definitions:
      if loc == [ "loom" ] then
        builtins.foldl' (sum: { file, value }: sum + value) 0 definitions
      else
        throw "the merge received a different option location";
  };
  modules = [
    { options.loom = genMerge.mkOption { inherit type; }; }
    {
      _file = "warp.nix";
      loom = 3;
    }
    {
      _file = "weft.nix";
      loom = 5;
    }
  ];
in
{
  authoredLeafGen = (genMerge.evalModuleTree { } modules).config.loom;
  authoredLeafStock = (lib.evalModules { inherit modules; }).config.loom;
}
