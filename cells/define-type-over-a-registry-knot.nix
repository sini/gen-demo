# `define-type-over-a-registry-knot` — den-hoag-hg78r. A bobbin's `weave` is an `attrsOf` of a submodule whose
# module set declares one option per bobbin, named by each bobbin's own `name`: it reads back into the registry
# being built. Placed through the published `defineType`, alone and under `mkOptionType`, the door's idempotence
# question (is this record still the record it completed?) is asked of the fields a door reads, never of the
# fields the module set itself decides, so the registry evaluates on every evaluator and serves what the bare
# `attrsOf` serves. The bare form is the control.
{
  asserts,
  genSchema,
  genMerge,
}:
let
  T = genMerge.types;
  weave =
    bobbins:
    T.attrsOf (
      T.submodule {
        imports = map (b: {
          options."pick-${b.name}" = genMerge.mkOption {
            type = T.str;
            default = b.spool;
          };
        }) (builtins.attrValues bobbins);
      }
    );
  served =
    door:
    let
      kinds = genSchema.evalSchema { } [
        {
          config.schema.bobbin = {
            options.spool = genMerge.mkOption { type = T.str; };
            options.weave = genMerge.mkOption {
              type = door (weave loom.config.bobbins);
              default = { };
            };
          };
        }
      ];
      loom = genMerge.evalModuleTree { } [
        {
          options.bobbins = genSchema.mkInstanceRegistry { } kinds.bobbin;
          config.bobbins.damask = {
            spool = "linen";
            weave.warp = { };
          };
          config.bobbins.faille.spool = "pewter";
        }
      ];
    in
    {
      inherit (loom.config.bobbins.damask) spool weave;
    };
  bare = served (s: s);
in
{
  construct = [ "a-define-type-over-a-registry-knot-serves" ];
  check = asserts (
    served T.defineType == bare
    && served (s: genMerge.mkOptionType (T.defineType s)) == bare
    &&
      bare.weave == {
        warp = {
          pick-damask = "linen";
          pick-faille = "pewter";
        };
      }
  );
}
