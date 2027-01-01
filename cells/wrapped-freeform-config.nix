{
  asserts,
  genMerge,
  lib,
}:
let
  t = genMerge.types;
  union = t.oneOf [
    t.bool
    (t.attrsOf t.anything)
  ];
  modules = [
    { config = lib.mkAfter { collar = false; }; }
    { config.collar = true; }
  ];
  read =
    type:
    builtins.removeAttrs (lib.evalModules { modules = [ { freeformType = type; } ] ++ modules; }).config
      [ "_module" ];
in
{
  construct = [ "stock-engine-keeps-wrapped-freeform-config" ];
  check = asserts (
    read union == read lib.types.toml
    &&
      read union == {
        _type = "order";
        priority = 1500;
        content.collar = false;
        collar = true;
      }
  );
}
