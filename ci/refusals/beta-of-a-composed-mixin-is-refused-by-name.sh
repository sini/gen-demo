# shellcheck shell=bash
# ── `beta` of a composed mixin is refused BY NAME, catchably; so is an unmet `requires` in one ──
# The Beta direction lays one mixin under the record it meets, and a composition is a sequence of
# applications with no single place to lay. Before, `beta` was accepted there and the composition
# laid the base over itself. The unplanted arm puts `beta` on the member, as the refusal says to, and
# reads the base's own value. The second pair holds a member's `requires` against the record: a
# member declaring `port` without adding it once hid the need, and the refusal names the member.
row_beta_of_a_composed_mixin_is_refused_by_name='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  schema = gen.lib.substrate.schema;
  record = gen.lib.substrate.algebra.record;
  offer = schema.mkMixin { name = "offer"; } (_: { cipher = "offered"; });
  on = m: record.select "cipher" (schema.applyMixin m (record.fromAttrs { cipher = "own"; }) "service");
  betaGreen = on (schema.composeMixins [ (schema.beta offer) ]);
  betaRed = on (schema.beta (schema.composeMixins [ offer ]));
  port = name: fields: schema.mkMixin { inherit name; provides = [ "port" ]; } (_: fields);
  reader = schema.mkMixin { requires = [ "port" ]; name = "reader"; } (_: { });
  requiresGreen = on (schema.composeMixins [ (port "provider" { port = 80; }) reader ]);
  requiresRed = on (schema.composeMixins [ (port "false-declarer" { }) reader ]);
  caught = if (builtins.tryEval betaRed).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 beta-of-a-composed-mixin-is-refused-by-name unplanted (\`beta\` on a member of a composition is served, the base's value first)" \
  "${row_beta_of_a_composed_mixin_is_refused_by_name/BODY/betaGreen}" 0 "" "$tmpdir/beta-of-a-composed-mixin-is-refused-by-name-green.err" 'own'
check "T5 beta-of-a-composed-mixin-is-refused-by-name planted   (\`beta\` of a composition is refused by name)" \
  "${row_beta_of_a_composed_mixin_is_refused_by_name/BODY/betaRed}" 1 "gen-schema.beta: a composed mixin has no Beta direction" \
  "$tmpdir/beta-of-a-composed-mixin-is-refused-by-name-red.err"
check "T5 beta-of-a-composed-mixin-is-refused-by-name unplanted (a member's \`requires\` an earlier member meets is served)" \
  "${row_beta_of_a_composed_mixin_is_refused_by_name/BODY/requiresGreen}" 0 "" "$tmpdir/beta-of-a-composed-mixin-is-refused-by-name-requires-green.err" 'own'
check "T5 beta-of-a-composed-mixin-is-refused-by-name planted   (a member's unmet \`requires\` is refused, naming the member)" \
  "${row_beta_of_a_composed_mixin_is_refused_by_name/BODY/requiresRed}" 1 "gen-schema: mixin 'reader' requires [port], which kind 'service' does not have" \
  "$tmpdir/beta-of-a-composed-mixin-is-refused-by-name-requires-red.err"
check "T5 beta-of-a-composed-mixin-is-refused-by-name catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_beta_of_a_composed_mixin_is_refused_by_name/BODY/caught}" 0 "" "$tmpdir/beta-of-a-composed-mixin-is-refused-by-name-catch.err" 'CAUGHT'
