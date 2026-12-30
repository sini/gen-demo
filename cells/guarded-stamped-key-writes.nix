# `guarded-stamped-key-writes`: the aspect type writes `key` and `id_hash`. A guarded definition that writes
# the stamped value itself, under `mkForce` or `mkIf`, is served as the same definitions with no guard are,
# and another value is refused.
{
  asserts,
  genAspects,
  genMerge,
}:
let
  guards = genAspects.mkGuardVocab { };
  schema = genAspects.mkAspectSchema { };
  place =
    bodies:
    (genMerge.evalModuleTree { } (
      [
        { options.schema = schema.schemaOption; }
        (schema.mkAspectModule { })
      ]
      ++ map (body: { config.aspects.sample = body; }) bodies
    )).config.aspects.sample;
  stamped = place [ { } ];
  writes = field: value: [
    { ${field} = genMerge.mkForce value; }
    { ${field} = genMerge.mkIf true value; }
  ];
  plain = field: value: (place (writes field value)).${field};
  fired =
    field: value:
    (guards.applyGuard { } (place (map guards.vocab.always (writes field value)))).${field};
  served =
    field:
    plain field stamped.${field} == stamped.${field}
    && fired field stamped.${field} == stamped.${field};
  refused = field: !(builtins.tryEval (fired field "other")).success;
in
{
  construct = [ "guard-carrier-merges-by-the-module-law" ];
  check = asserts (served "key" && served "id_hash" && refused "key" && refused "id_hash");
}
