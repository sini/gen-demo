# shellcheck shell=bash
# ── row 98 -- strict mode names the undeclared KEY, lists the declared keys, and its remedy works
#    (ADR-0025 item 1) ──
# A strict kind's freeform type is merged at the instance's level, so the refusal used to name the
# INSTANCE (`instancePewter`) and print a remedy declaring an option of that name, which changed
# nothing. The remedy names no path: where a kind's declaration is writable depends on its mount,
# which the refusal cannot see (gen-schema, den-hoag-nmgj5), so it lists the declared keys and says
# to declare the missing option on the kind's schema. The unplanted arm declares the missing option
# and asserts a STDOUT VALUE carrying the key, so a refusal whose remedy does not work cannot pass
# beside it. The planted arm is one check per message line: a wanted string holding a newline is a
# set of alternatives to `grep -F`. The first stops before the defining-file clause, which names
# gen-merge's anonymous-module token rather than anything strict decides.
row_strict_mode_names_the_undeclared_key='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  schema = gen.lib.substrate.schema;
  merge = gen.lib.modules.merge;
  gauge = merge.mkOption { type = merge.types.int; };
  thimble = extra: (merge.evalModuleTree { } ([
    { options.schema = schema.mkSchemaOption { }; }
    { config.schema.thimble.options.declaredGauge = gauge; }
  ] ++ extra)).config.schema.thimble;
  bolt = extra: (merge.evalModuleTree { } [
    { options.bolts = schema.mkInstanceRegistry { } (thimble extra); }
    { config.bolts.instancePewter = { declaredGauge = 3; undeclaredWelt = 5; }; }
  ]).config.bolts.instancePewter;
  planted = bolt [ ];
  remedied = bolt [ { config.schema.thimble.options.undeclaredWelt = gauge; } ];
  unplanted = builtins.toJSON [ remedied.declaredGauge remedied.undeclaredWelt ];
  refused = builtins.toJSON planted.undeclaredWelt;
  caught = if (builtins.tryEval (builtins.deepSeq planted true)).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 strict-mode-names-the-undeclared-key unplanted (the missing option declared, the key reads back)" \
  "${row_strict_mode_names_the_undeclared_key/BODY/unplanted}" 0 "" "$tmpdir/strict-mode-names-the-undeclared-key-green.err" '[3,5]'
check "T5 strict-mode-names-the-undeclared-key planted   (an undeclared key is named, at the instance)" \
  "${row_strict_mode_names_the_undeclared_key/BODY/refused}" 1 \
  'STRICT MODE: "undeclaredWelt" is not declared on thimble (instance at bolts.instancePewter' \
  "$tmpdir/strict-mode-names-the-undeclared-key-red.err"
check "T5 strict-mode-names-the-undeclared-key keys      (the refusal lists the keys the kind declares)" \
  "${row_strict_mode_names_the_undeclared_key/BODY/refused}" 1 \
  'Declared keys on thimble: _identity, declaredGauge, name.' \
  "$tmpdir/strict-mode-names-the-undeclared-key-keys.err"
check "T5 strict-mode-names-the-undeclared-key remedy    (the refusal's remedy names no path)" \
  "${row_strict_mode_names_the_undeclared_key/BODY/refused}" 1 \
  "Fix: declare the missing option on thimble's schema if you own it, or use one of the declared keys." \
  "$tmpdir/strict-mode-names-the-undeclared-key-fix.err"
check "T5 strict-mode-names-the-undeclared-key catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_strict_mode_names_the_undeclared_key/BODY/caught}" 0 "" "$tmpdir/strict-mode-names-the-undeclared-key-catch.err" 'CAUGHT'
