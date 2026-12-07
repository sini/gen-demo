# shellcheck shell=bash
# ── row 165 -- an unknown argument at a framework root entry is refused BY NAME, catchably
#    (closed-formals convention, root entries; ADR-0025 item 1) ──
# Each root's attrset pattern was closed, so an argument it does not declare aborted UNCATCHABLY
# (`called with unexpected argument`), in Nix's words and not the root's. The root now opens its
# pattern and checks its arguments with its own `prelude.checkOptions` against its own formals
# before any other dependency is forced, so the same violation names the root, the argument and
# the accepted set, and `builtins.tryEval` sees it. The root is reached through the hub's pinned
# member input and applied with `dep` and `wire` stubbed and `src` throwing, so no arm fetches:
# the unplanted arm asserts the wired dependency names, and the arms differ by the one argument.
row_unknown_option_on_framework_root_entries='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  apply =
    member: extra:
    import gen.inputs.${member} (
      {
        prelude = gen.lib.substrate.prelude;
        dep = segs: segs;
        wire = args: args;
        src = _: throw "a root entry row must not fetch";
      }
      // extra
    );
  noStub = { };
  # gen-inspect applies its gen-program default through `src`, which bypasses `dep`; a stub stands in.
  programStub = { program = "stub"; };
  green = member: extra: builtins.toJSON (builtins.attrNames (apply member extra).deps);
  red = member: extra: builtins.deepSeq (apply member (extra // { bogus = 1; })) "ADMITTED";
  caught = member: extra: if (builtins.tryEval (builtins.deepSeq (apply member (extra // { bogus = 1; })) true)).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 unknown-option-on-framework-root-entries-gen-settings unplanted (the root given only its declared arguments wires its dependencies)" \
  "${row_unknown_option_on_framework_root_entries/BODY/green \"gen-settings\" noStub}" 0 "" "$tmpdir/unknown-option-on-framework-root-entries-gen-settings-green.err" '["algebra","bind","graph","identity","prelude","schema","types"]'
check "T5 unknown-option-on-framework-root-entries-gen-settings planted   (an unknown argument at the gen-settings root is refused BY NAME, before any fetch)" \
  "${row_unknown_option_on_framework_root_entries/BODY/red \"gen-settings\" noStub}" 1 \
  "gen-settings: 'bogus' is not an option of this door; the options are closed (accepted: 'algebra', 'bind', 'dep', 'graph', 'identity', 'inputs', 'prelude', 'schema', 'src', 'types', 'wire') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-framework-root-entries-gen-settings-red.err"
check "T5 unknown-option-on-framework-root-entries-gen-settings catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_framework_root_entries/BODY/caught \"gen-settings\" noStub}" 0 "" "$tmpdir/unknown-option-on-framework-root-entries-gen-settings-catch.err" 'CAUGHT'
check "T5 unknown-option-on-framework-root-entries-gen-assemble unplanted (the root given only its declared arguments wires its dependencies)" \
  "${row_unknown_option_on_framework_root_entries/BODY/green \"gen-assemble\" noStub}" 0 "" "$tmpdir/unknown-option-on-framework-root-entries-gen-assemble-green.err" '["algebra","prelude","scope"]'
check "T5 unknown-option-on-framework-root-entries-gen-assemble planted   (an unknown argument at the gen-assemble root is refused BY NAME, before any fetch)" \
  "${row_unknown_option_on_framework_root_entries/BODY/red \"gen-assemble\" noStub}" 1 \
  "gen-assemble: 'bogus' is not an option of this door; the options are closed (accepted: 'algebra', 'dep', 'inputs', 'prelude', 'scope', 'src', 'wire') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-framework-root-entries-gen-assemble-red.err"
check "T5 unknown-option-on-framework-root-entries-gen-assemble catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_framework_root_entries/BODY/caught \"gen-assemble\" noStub}" 0 "" "$tmpdir/unknown-option-on-framework-root-entries-gen-assemble-catch.err" 'CAUGHT'
check "T5 unknown-option-on-framework-root-entries-gen-program unplanted (the root given only its declared arguments wires its dependencies)" \
  "${row_unknown_option_on_framework_root_entries/BODY/green \"gen-program\" noStub}" 0 "" "$tmpdir/unknown-option-on-framework-root-entries-gen-program-green.err" '["algebra","identity","prelude","scope"]'
check "T5 unknown-option-on-framework-root-entries-gen-program planted   (an unknown argument at the gen-program root is refused BY NAME, before any fetch)" \
  "${row_unknown_option_on_framework_root_entries/BODY/red \"gen-program\" noStub}" 1 \
  "gen-program: 'bogus' is not an option of this door; the options are closed (accepted: 'algebra', 'dep', 'identity', 'inputs', 'prelude', 'scope', 'src', 'wire') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-framework-root-entries-gen-program-red.err"
check "T5 unknown-option-on-framework-root-entries-gen-program catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_framework_root_entries/BODY/caught \"gen-program\" noStub}" 0 "" "$tmpdir/unknown-option-on-framework-root-entries-gen-program-catch.err" 'CAUGHT'
check "T5 unknown-option-on-framework-root-entries-gen-inspect unplanted (the root given only its declared arguments wires its dependencies)" \
  "${row_unknown_option_on_framework_root_entries/BODY/green \"gen-inspect\" programStub}" 0 "" "$tmpdir/unknown-option-on-framework-root-entries-gen-inspect-green.err" '["graph","prelude","program","scope","select"]'
check "T5 unknown-option-on-framework-root-entries-gen-inspect planted   (an unknown argument at the gen-inspect root is refused BY NAME, before any fetch)" \
  "${row_unknown_option_on_framework_root_entries/BODY/red \"gen-inspect\" programStub}" 1 \
  "gen-inspect: 'bogus' is not an option of this door; the options are closed (accepted: 'dep', 'graph', 'inputs', 'prelude', 'program', 'scope', 'select', 'src', 'wire') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-framework-root-entries-gen-inspect-red.err"
check "T5 unknown-option-on-framework-root-entries-gen-inspect catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_framework_root_entries/BODY/caught \"gen-inspect\" programStub}" 0 "" "$tmpdir/unknown-option-on-framework-root-entries-gen-inspect-catch.err" 'CAUGHT'
check "T5 unknown-option-on-framework-root-entries-gen-delivery unplanted (the root given only its declared arguments wires its dependencies)" \
  "${row_unknown_option_on_framework_root_entries/BODY/green \"gen-delivery\" noStub}" 0 "" "$tmpdir/unknown-option-on-framework-root-entries-gen-delivery-green.err" '["algebra","aspects","graph","identity","prelude","scope"]'
check "T5 unknown-option-on-framework-root-entries-gen-delivery planted   (an unknown argument at the gen-delivery root is refused BY NAME, before any fetch)" \
  "${row_unknown_option_on_framework_root_entries/BODY/red \"gen-delivery\" noStub}" 1 \
  "gen-delivery: 'bogus' is not an option of this door; the options are closed (accepted: 'algebra', 'aspects', 'dep', 'graph', 'identity', 'inputs', 'prelude', 'scope', 'src', 'wire') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-framework-root-entries-gen-delivery-red.err"
check "T5 unknown-option-on-framework-root-entries-gen-delivery catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_framework_root_entries/BODY/caught \"gen-delivery\" noStub}" 0 "" "$tmpdir/unknown-option-on-framework-root-entries-gen-delivery-catch.err" 'CAUGHT'
