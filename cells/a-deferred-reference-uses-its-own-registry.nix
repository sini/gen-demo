{
  asserts,
  genMerge,
  genSchema,
}:
let
  inherit (genMerge) evalModuleTree mkOption types;
  inherit (genSchema) declarationOf evalSchema mkInstanceRegistry;
  kind =
    (evalSchema { } [
      {
        config.schema.trait.options = {
          needs = mkOption {
            type = types.nullOr (declarationOf "trait");
            default = null;
          };
          tag = mkOption {
            type = types.str;
            identity = false;
          };
        };
      }
    ]).trait;
  read =
    binding: derive:
    (evalModuleTree { } [
      (
        { config, ... }:
        {
          options.traits = mkInstanceRegistry {
            inherit derive;
            ${if binding == "own" then "ownRefs" else "refs"}.needs =
              {
                own = { };
                direct = config.otherTraits;
                # the binding that read the other registry inside an entry and this one outside it
                two-answers = {
                  instances = config.otherTraits;
                  deferred = true;
                };
              }
              .${binding};
            extraModules = [
              ({ config, ... }: {
                options.neighbourTag = mkOption {
                  type = types.str;
                  default = config.needs.tag;
                };
              })
            ];
          } kind;
          options.otherTraits = mkInstanceRegistry {
            refs.needs = config.otherTraits;
          } kind;
          config = {
            traits = {
              a = {
                tag = "reader";
                needs = {
                  __reference = 1;
                  kind = "trait";
                  fields.name = "b";
                };
              };
              b.tag = "raw";
            };
            otherTraits = {
              a.tag = "reader";
              b.tag = "other";
            };
          };
        }
      )
    ]).config.traits;
  tags = traits: [
    traits.a.neighbourTag
    traits.a.needs.tag
    traits.b.tag
  ];
in
{
  construct = [ "a-deferred-reference-points-back-to-its-own-kind" ];
  check = asserts (
    tags (read "own" null) == [
      "raw"
      "raw"
      "raw"
    ]
    &&
      map (v: (builtins.tryEval v).success) (tags (read "two-answers" null)) == [
        false
        false
        false
      ]
    &&
      tags (read "direct" null) == [
        "other"
        "other"
        "raw"
      ]
    &&
      tags (
        read "own" (_: {
          b.tag = "derived";
        })
      ) == [
        "derived"
        "raw"
        "derived"
      ]
  );
}
