# ── C21 — THE SCHEMA-INHERITANCE RELOCATION: A PLAIN-TREE `inherits` IS THE STAGED KIND ──
# (ADR-0016 ruling 7, ADR-0033, ADR-0025 item 1). §2.6 of the relocation moved every kind
# declaration off the live `config.schema.<k>` crossing and onto gen-schema's staged `evalSchema`
# pass, where a parent travels as a NAME instead of being read out of the tree being declared. On a
# plain module tree the kind entry desugars the same `inherits` onto the parent read off that tree
# (den-hoag-8c8pr), so one declaration composes one kind on either tree.
#
# THREE ARMS, ONE COMPOSITION ATTRIBUTE APART, over the corpus's real instrument: gen-aspects'
# own `schemaOption`, `mkInstanceRegistry`, and C17's `extraModules` inlet.
#   head       — `inherits = [ "hank" ]` on a plain `evalModuleTree`, desugared by the kind entry:
#                the same kind as `relocated`.
#   relocated  — `inherits = [ "hank" ]`, resolved by the staged pass.
#   no-inherit — the same staged tree with the parent dropped: the PERTURBATION.
#
# `hank` carries ONE primitive option, so it enters the identity key set (`name`/`selvage`/
# `spool` against `name`/`spool`): dropping the inheritance moves the KEY SET, which is where the
# perturbation is judged, since two declarations' stamps differ whatever their keys are. The
# no-inherit arm's content and key set are the corpus's own thimble's (`c17Thimble`/`c17Pewter`),
# which is what shows this instrument is the corpus's and not a lookalike built beside it.
#
# Exported as INSTANCES and KINDS, not only stamps, because the conjuncts are relations over the
# kind, the key set and the recompute. Asserted RELATIONALLY and never as a literal digest.
{
  genAspects,
  genMerge,
  inputs,
}:
let
  c21Schema = inputs.gen.lib.substrate.schema;
  c21AspectSchema = genAspects.mkAspectSchema (import ../aspect-cnf.nix);
  c21Parent = {
    options.selvage = genMerge.mkOption {
      type = genMerge.types.str;
      default = "bound";
    };
  };
  c21ThimbleWith =
    compose:
    compose
    // {
      options.aspects = genMerge.mkOption {
        type = genMerge.types.listOf genMerge.types.str;
        default = [ ];
      };
      options.spool = genMerge.mkOption { type = genMerge.types.str; };
    };
  c21HeadSchema =
    (genMerge.evalModuleTree { } [
      { options.schema = c21AspectSchema.schemaOption; }
      (
        { config, ... }:
        {
          config.schema.hank = c21Parent;
          config.schema.thimble = c21ThimbleWith { inherits = [ "hank" ]; };
        }
      )
    ]).config.schema;
  c21RelocatedSchema =
    compose:
    c21Schema.evalSchema { schemaOption = c21AspectSchema.schemaOption; } [
      {
        config.schema.hank = c21Parent;
        config.schema.thimble = c21ThimbleWith compose;
      }
    ];
  c21Instance =
    kind:
    (genMerge.evalModuleTree { } [
      { imports = [ (c21AspectSchema.mkAspectModule { }) ]; }
      {
        options.thimbles = c21Schema.mkInstanceRegistry {
          extraModules = [
            {
              options.shirring = genMerge.mkOption {
                type = genMerge.types.str;
                default = "gathered";
              };
            }
          ];
        } kind;
      }
      {
        config.thimbles.pewter = {
          aspects = [ "stitch" ];
          spool = "linen";
        };
      }
    ]).config.thimbles.pewter;
  c21HeadKind = c21HeadSchema.thimble;
  c21RelocatedKind = (c21RelocatedSchema { inherits = [ "hank" ]; }).thimble;
  c21NoInheritKind = (c21RelocatedSchema { }).thimble;
  c21HeadInstance = c21Instance c21HeadKind;
  c21RelocatedInstance = c21Instance c21RelocatedKind;
  c21NoInheritInstance = c21Instance c21NoInheritKind;
in
{
  inherit
    c21Schema
    c21AspectSchema
    c21Parent
    c21ThimbleWith
    c21HeadSchema
    c21RelocatedSchema
    c21Instance
    c21HeadKind
    c21RelocatedKind
    c21NoInheritKind
    c21HeadInstance
    c21RelocatedInstance
    c21NoInheritInstance
    ;
}
