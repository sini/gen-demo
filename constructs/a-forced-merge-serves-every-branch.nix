# ── A PRIORITY OVER A CONFIG-LEVEL MERGE APPLIES TO EACH BRANCH ──
# One module forces a merge of two definition sets, each defining the `stitches` list and the open `welt`
# record. Each branch is its own definition at the forced priority, so `stitches` holds both entries in
# branch order and beats the plain definition beside it, and `welt` holds both keys. An override-73 pair
# beside a losing `mkDefault` whose payload throws is two winning definitions, both in the pair's file.
{ genMerge }:
let
  fmsTree = genMerge.evalModuleTree { } [
    {
      options.stitches = genMerge.mkOption {
        type = genMerge.types.listOf genMerge.types.str;
        default = [ ];
      };
      options.welt = genMerge.mkOption { type = genMerge.types.anything; };
      options.gusset = genMerge.mkOption { type = genMerge.types.anything; };
    }
    {
      config = genMerge.mkForce (
        genMerge.mkMerge [
          {
            stitches = [ "pewter" ];
            welt.hem = 1;
          }
          {
            stitches = [ "damask" ];
            welt.seam = 2;
          }
        ]
      );
    }
    { stitches = [ "faille" ]; }
    {
      _file = "pair";
      config = genMerge.mkOverride 73 (
        genMerge.mkMerge [
          { gusset.hem = 1; }
          { gusset.seam = 2; }
        ]
      );
    }
    {
      _file = "loser";
      gusset = genMerge.mkDefault (throw "loser");
    }
  ];
in
{
  fmsRead = {
    inherit (fmsTree.config) stitches welt gusset;
    gussetFiles = map (d: d.file) fmsTree.options.gusset.definitionsWithLocations;
  };
}
