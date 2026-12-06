# `dunder-contracts` — C85, den-hoag-4kh.53.53 (G4). Eight records that cross from one gen library into
# another carry exactly the `__` keys their owners state as R12 contracts (each owner's AGENTS.md):
# gen-aspects' node data projected by gen-select's registry adapter carries gen-select's `__identity`;
# gen-aspects' `keyRef` (read by gen-link) carries `__keyRef`; a gen-schema kind value (read by
# gen-select) carries gen-algebra's `__mint` and gen-schema's `__sealed`, `__kindImports` (its parent
# kind values), `__kindCycleParents` and `__kindWitness` (the inheritance-cycle walk's parents as
# written and witness), `__kindAncestors` (its transitive ancestors, kind values keyed by mark) and
# `__kindContextFree` (whether its introspection is layered) and `__kindLineage` (its ancestors by name, each
# with its first path; den-hoag-f1iza), `__kindSelf` (its completion stamp, den-hoag-1a4f6) with `__witness` (the stamp's declaration gen-algebra's
# `conservativeEq` reads) and gen-types' `__okAt` (the type-identity index the kind steps, den-hoag-dwln8)
# beside Nix's own `__functor`;
# a gen-select selector (read by gen-dispatch) carries `__sel`; a door gen-prelude's `door` built for
# gen-merge (`evalModuleTree`, read as data by the options-first cells) carries gen-prelude's `__contract`
# beside Nix's `__functionArgs` and `__functor` (den-hoag-7gp66 P4 L0); and a composite type gen-merge
# completes over gen-types' checker record (`types.listOf types.int`) carries gen-types' `__okAt`, `__payload`,
# `__typeSelf` (the completion stamp) and `__stampReads` (the fields gen-merge's completion states), with
# gen-algebra's `__mint`, `__sealed` and `__witness` and gen-merge's `__phraseWithin` (den-hoag-7gp66 P4 L1);
# and gen-bind's contract record (`contract.nonEmpty`) carries none: its `__contract = true` marker had no
# reader and spelt gen-prelude's door-contract key with another meaning, so it was removed, and `? __contract`
# now tells a door alone (den-hoag-7gp66 P4 L2); and gen-merge's `pureModule` wrapper (read by gen-bind's `bind`,
# which drops it) carries gen-merge's `__pureModule` beside Nix's `__functor` (den-hoag-7gp66 P4 L3).
# It also holds the negative-presence cells for a retired key: gen-schema's surface no longer publishes
# `_internal` (den-hoag-7gp66 P4 L4, A2), so the hub's `substrate.schema` answers `false` to `? _internal`;
# and gen-link's surface no longer publishes its three test-only names `_hasRefPrefix`, `_recordHas` and
# `_scaffold` (den-hoag-7gp66 P4 L6, A2), so the hub's `aspects.link` answers `false` to each.
# Red when any of them grows ANY new `__` key, declared or not, or loses one. This is the corpus declaration of those crossings; whether each
# key has its contract line is the census's to say, not this cell's.
{
  asserts,
  c16Ctx,
  genAspects,
  genBind,
  genLink,
  genMerge,
  genSelect,
  inputs,
}:
let
  schema = inputs.gen.lib.substrate.schema;
  dunder = v: builtins.filter (k: builtins.substring 0 2 k == "__") (builtins.attrNames v);
  kind =
    (genMerge.evalModuleTree { } [
      { options.schema = schema.mkSchemaOption { }; }
      { config.schema.selvage.options.ends = genMerge.mkOption { type = genMerge.types.int; }; }
    ]).config.schema.selvage;
in
{
  construct = [ "keys-crossing-between-libraries" ];
  check = asserts (
    dunder (c16Ctx.data "hemline/placket") == [ "__identity" ]
    && dunder (genAspects.keyRef "mill/stitch") == [ "__keyRef" ]
    &&
      dunder kind == [
        "__functor"
        "__keyEq"
        "__kindAncestors"
        "__kindContextFree"
        "__kindCycleParents"
        "__kindImports"
        "__kindLineage"
        "__kindSelf"
        "__kindWitness"
        "__mint"
        "__moduleKey"
        "__okAt"
        "__sealed"
        "__witness"
      ]
    && dunder (genSelect.kind kind) == [ "__sel" ]
    &&
      dunder genMerge.evalModuleTree == [
        "__contract"
        "__functionArgs"
        "__functor"
      ]
    &&
      dunder (genMerge.types.listOf genMerge.types.int) == [
        "__mint"
        "__okAt"
        "__payload"
        "__phraseWithin"
        "__sealed"
        "__stampReads"
        "__typeSelf"
        "__witness"
      ]
    && dunder genBind.contract.nonEmpty == [ ]
    &&
      dunder (genMerge.pureModule (_: { })) == [
        "__functor"
        "__pureModule"
      ]
    && (schema ? _internal) == false
    && (genLink ? _hasRefPrefix) == false
    && (genLink ? _recordHas) == false
    && (genLink ? _scaffold) == false
  );
}
