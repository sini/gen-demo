# `settings-reference-folds-beside-other-keys` — at gen-settings, `bobbin`'s `tension` is a
# `recursive` field: `warp` by default, and one layer refers to `thimble`'s `tension`, which holds
# `weft`. The reference contributes its target's keys as the written value would, so both keys are
# read, through `resolveAll` and through `resolveOne`; as the default, it yields to a later layer. A
# reference to something that is no attribute set is refused there. Controls: the value written out in
# place of the reference reads the same, and under `replace` the reference still replaces the field.
# Red while a reference replaced everything folded with it.
{ asserts, genSettings }:
let
  bobbin = {
    name = "bobbin";
    id_hash = "b0bb1ab0bb1ab0bb";
  };
  thimble = {
    name = "thimble";
    id_hash = "7h1mb1e07h1mb1e0";
  };
  layer = value: {
    scope = { };
    rendered = "loom";
    via = null;
    inherit value;
  };
  weft.weft = 2;
  ref = field: genSettings.mkDeclaration thimble [ field ];
  source = {
    schema = genSettings.mkSchema thimble {
      tension = {
        default = weft;
        merge = "recursive";
      };
      dye.default = "madder";
    };
    layers = [ ];
  };
  schemaOf = merge: default: genSettings.mkSchema bobbin { tension = { inherit default merge; }; };
  tension =
    merge: default: layers:
    (genSettings.resolveAll [
      source
      {
        schema = schemaOf merge default;
        layers = map (value: layer { tension = value; }) layers;
      }
    ]).value.bobbin.tension;
  alone =
    (genSettings.resolveOne { resolveRef = _: weft; } (schemaOf "recursive" { warp = 1; }) [
      (layer { tension = ref "tension"; })
    ]).value.tension;
  both = {
    warp = 1;
    weft = 2;
  };
  answers = e: (builtins.tryEval (builtins.deepSeq e null)).success;
in
{
  construct = [ "a-settings-reference-contributes-its-targets-keys" ];
  check = asserts (
    tension "recursive" { warp = 1; } [ (ref "tension") ] == both
    && alone == both
    &&
      tension "recursive" (ref "tension") [
        {
          warp = 1;
          weft = 3;
        }
      ] == {
        warp = 1;
        weft = 3;
      }
    && !answers (tension "recursive" { warp = 1; } [ (ref "dye") ])
    && tension "recursive" { warp = 1; } [ weft ] == both
    && tension "replace" { warp = 1; } [ (ref "tension") ] == weft
  );
}
