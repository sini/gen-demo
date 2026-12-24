# shellcheck shell=bash
# ── a throwing literal in a policy body names its path at an aspect position ──
# gen-program refuses a clause whose literal throws when read (`lit (throw …)`) as
# `policy-body/lit-payload-throws`. gen-algebra's witness for it carries a present `message = null`
# (`tryEval` keeps only that the value failed), and gen-program's record states its own message:
# the literal path and the remedy. Forwarded unread into an aspect's `includes`, the record is
# refused by name at the aspect position, and gen-aspects carries that message as "Its message: …".
# The unplanted arm is the same body with a literal that reads: it is admitted, its value read.
row_a_throwing_literal_in_a_policy_body_names_its_path_at_an_aspect_position='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  aspects = gen.lib.aspects.aspects;
  program = gen.lib.framework.program;
  merge = gen.lib.modules.merge;
  t = (gen.lib.substrate.algebra.term gen.lib.substrate.identity.hashIdentity).term;
  place = defs: (merge.evalModuleTree { } [
      { options.aspects = (aspects.mkAspectSchema { keySemantics.nixos.category = "class"; }).mkAspectOption { }; }
      { config.aspects = defs; }
    ]).config.aspects;
  bodyWith = literal: program.body {
    name = "selvage-rule";
    declared = [ "thimble" ];
    clauses = [ { ctor = "member"; kind = "selvage"; when = t.has "thimble"; payload.weft = t.lit literal; } ];
  };
  thrown = bodyWith (throw "the weft literal is broken");
  green = let r = bodyWith "brass"; in if r.refused or false then "REFUSED " + r.code else "admitted";
  red = builtins.deepSeq (place { selvage.includes = [ thrown ]; }).selvage.includes "admitted";
  caught = if (builtins.tryEval (builtins.deepSeq (place { selvage.includes = [ thrown ]; }).selvage.includes true)).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 a-throwing-literal-in-a-policy-body-names-its-path-at-an-aspect-position unplanted (a literal that reads is admitted)" \
  "${row_a_throwing_literal_in_a_policy_body_names_its_path_at_an_aspect_position/BODY/green}" 0 "" \
  "$tmpdir/a-throwing-literal-in-a-policy-body-names-its-path-at-an-aspect-position-green.err" 'admitted'
check "T5 a-throwing-literal-in-a-policy-body-names-its-path-at-an-aspect-position planted   (refused at includes by name, carrying the record's message: the literal path and the remedy)" \
  "${row_a_throwing_literal_in_a_policy_body_names_its_path_at_an_aspect_position/BODY/red}" 1 \
  "with code \`policy-body/lit-payload-throws\`, not an aspect. A call that returns its refusals as values refused, and its result was placed here unread; read the refusal where it was returned. Its message: a value in this clause's term fails when it is read (at its literal path []); Nix keeps only that it failed, not its message, so the value itself must be corrected." \
  "$tmpdir/a-throwing-literal-in-a-policy-body-names-its-path-at-an-aspect-position-red.err"
check "T5 a-throwing-literal-in-a-policy-body-names-its-path-at-an-aspect-position catchable  (the refusal is caught by tryEval, not an abort)" \
  "${row_a_throwing_literal_in_a_policy_body_names_its_path_at_an_aspect_position/BODY/caught}" 0 "" \
  "$tmpdir/a-throwing-literal-in-a-policy-body-names-its-path-at-an-aspect-position-catch.err" 'CAUGHT'
