# shellcheck shell=bash
# ── row 164 -- an unknown argument at a modules and aspects root entry is refused BY NAME, catchably
#    (closed-formals convention, root entries; ADR-0025 item 1) ──
# Each root's attrset pattern was closed, so an argument it does not declare aborted UNCATCHABLY
# (`called with unexpected argument`), in Nix's words and not the root's. The root now opens its
# pattern and checks its arguments with its own `prelude.checkOptions` against its own formals
# before any other dependency is forced, so the same violation names the root, the argument and
# the accepted set, and `builtins.tryEval` sees it. The root is reached through the hub's pinned
# member input and applied with `dep` and `wire` stubbed and `src` throwing, so no arm fetches:
# the unplanted arm asserts the wired dependency names, and the arms differ by the one argument.
row_unknown_option_on_modules_and_aspects_root_entries='let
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
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-types unplanted (the root given only its declared arguments wires its dependencies)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/green \"gen-types\" noStub}" 0 "" "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-types-green.err" '["algebra","identity","prelude"]'
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-types planted   (an unknown argument at the gen-types root is refused BY NAME, before any fetch)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/red \"gen-types\" noStub}" 1 \
  "gen-types: 'bogus' is not an option of this door; the options are closed (accepted: 'algebra', 'dep', 'identity', 'inputs', 'prelude', 'src', 'wire') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-types-red.err"
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-types catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/caught \"gen-types\" noStub}" 0 "" "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-types-catch.err" 'CAUGHT'
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-merge unplanted (the root given only its declared arguments wires its dependencies)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/green \"gen-merge\" noStub}" 0 "" "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-merge-green.err" '["memo","prelude","scope","types"]'
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-merge planted   (an unknown argument at the gen-merge root is refused BY NAME, before any fetch)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/red \"gen-merge\" noStub}" 1 \
  "gen-merge: 'bogus' is not an option of this door; the options are closed (accepted: 'dep', 'inputs', 'memo', 'prelude', 'scope', 'src', 'types', 'wire') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-merge-red.err"
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-merge catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/caught \"gen-merge\" noStub}" 0 "" "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-merge-catch.err" 'CAUGHT'
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-aspects unplanted (the root given only its declared arguments wires its dependencies)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/green \"gen-aspects\" noStub}" 0 "" "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-aspects-green.err" '["algebra","identity","merge","prelude","schema"]'
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-aspects planted   (an unknown argument at the gen-aspects root is refused BY NAME, before any fetch)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/red \"gen-aspects\" noStub}" 1 \
  "gen-aspects: 'bogus' is not an option of this door; the options are closed (accepted: 'algebra', 'dep', 'identity', 'inputs', 'merge', 'prelude', 'schema', 'src', 'wire') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-aspects-red.err"
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-aspects catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/caught \"gen-aspects\" noStub}" 0 "" "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-aspects-catch.err" 'CAUGHT'
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-link unplanted (the root given only its declared arguments wires its dependencies)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/green \"gen-link\" noStub}" 0 "" "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-link-green.err" '["algebra","aspects","prelude","schema","scope","view"]'
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-link planted   (an unknown argument at the gen-link root is refused BY NAME, before any fetch)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/red \"gen-link\" noStub}" 1 \
  "gen-link: 'bogus' is not an option of this door; the options are closed (accepted: 'algebra', 'aspects', 'dep', 'inputs', 'prelude', 'schema', 'scope', 'src', 'view', 'wire') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-link-red.err"
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-link catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/caught \"gen-link\" noStub}" 0 "" "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-link-catch.err" 'CAUGHT'
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-class unplanted (the root given only its declared arguments wires its dependencies)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/green \"gen-class\" noStub}" 0 "" "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-class-green.err" '["merge","prelude"]'
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-class planted   (an unknown argument at the gen-class root is refused BY NAME, before any fetch)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/red \"gen-class\" noStub}" 1 \
  "gen-class: 'bogus' is not an option of this door; the options are closed (accepted: 'dep', 'inputs', 'merge', 'prelude', 'src', 'wire') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-class-red.err"
check "T5 unknown-option-on-modules-and-aspects-root-entries-gen-class catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_modules_and_aspects_root_entries/BODY/caught \"gen-class\" noStub}" 0 "" "$tmpdir/unknown-option-on-modules-and-aspects-root-entries-gen-class-catch.err" 'CAUGHT'
