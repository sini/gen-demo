# shellcheck shell=bash
# ── row 101 -- gen-schema's `ref` is renamed `declarationOf` (den-hoag-2zjg1; C87) ──
# The type of a field holding a declaration is `declarationOf`; the old name is no published name
# (den-hoag-ufv7b): the planted arm reaches it and meets the evaluator's missing-attribute error. The
# unplanted arm builds the same field through `declarationOf` and asserts a STDOUT
# VALUE, its type name, so a schema that refused everything cannot pass it. Every addressing is
# bound in the prelude: a `}` inside a `${row_gen_schemas_retired_ref/BODY/...}` replacement would end the expansion early.
row_gen_schemas_retired_ref='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  schema = gen.lib.substrate.schema;
  green = (schema.declarationOf "aglet").name;
  red = builtins.seq (schema.ref "aglet") "admitted";
in BODY'
check "T5 gen-schemas-retired-ref unplanted (the field typed through declarationOf answers)" \
  "${row_gen_schemas_retired_ref/BODY/green}" 0 "" "$tmpdir/gen-schemas-retired-ref-green.err" 'declarationOf(aglet)'
check "T5 gen-schemas-retired-ref planted   (the old name is no published name: the evaluator names the missing attribute)" \
  "${row_gen_schemas_retired_ref/BODY/red}" 1 \
  "attribute 'ref' missing" "$tmpdir/gen-schemas-retired-ref-red.err"
