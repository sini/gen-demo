# `identity-regimes` — C56, den-hoag-3f39. gen-algebra's intensional identity under ADR-0034,
# composed with the hub's ONE mint (`substrate.identity.hashIdentity`) rather than a stub: the
# encoder `mkIntensional` over a `basting` registry and `conservativeEq`.
#
# The six `checks` items (the two throw-refusals, `revision` required and a lambda in `args`, are
# `ci/refusals/intensional-encoders-two-throw-refusals.sh`):
#   1. a registered construction DECIDES ONE TYPE AND KEYS NOTHING (den-hoag-6orb8 U1; den-hoag-hhki8):
#      it carries no exact identity (no digest, so no key site keys on it), and its declared
#      comparison subject carries the relation, not the name — one coordinate built twice is one
#      value, differing `args` are two, and the two carry EQUAL names;
#   2. the registry coordinate is in the subject — one `(ctor, args)` under two `revision`s is two,
#      names equal again. Its negative arm (same members, same revision, different builder bodies ⇒
#      ONE value) is undiscriminable by any builtin and is a declared residue, not a cell: asserting
#      the merge would be asserting the defect;
#   3. the SEALED regime compares the value whole: no type record carries a refusing field (the
#      identity demand is gen-types' `idOf`, den-hoag-6orb8 A1), so a refusal under `__id` surfaces,
#      catchably, exactly as one under an ordinary key does, beside inert controls that decide both
#      ways. A self-referential payload aborts the evaluator uncatchably and no cell can hold it;
#   4. the search runner is RETIRED (den-hoag-b7u1v): gen-algebra publishes no `search`, so no key
#      site reads the regime outside the regime's own readers;
#   5. the UNMIGRATED regime decides on content, not the name — one program point, one shared `fn`,
#      differing inert `closure` ⇒ refused by name (no mint, not provably one value: den-hoag-jv430
#      Q3 "A"), while an equal closure still identifies. It is the
#      witness of ADR-0034's deleted name arm: a gen-algebra that still decides an unmigrated pair on
#      `name` alone calls this pair equal;
#   6. a `//` copy of a registered construction (an extension, another construction's subject carried
#      over, an operand rewritten) is refused by name: its declared subject no longer states it.
{
  asserts,
  genAlgebra,
  inputs,
}:
let
  inherit (genAlgebra)
    mkIntensional
    conservativeEq
    identityOf
    regimeTagOf
    ;
  mint = inputs.gen.lib.substrate.identity.hashIdentity;

  basting = {
    revision = "r1";
    members = {
      whipstitch = args: (v: s: s);
      backstitch = args: (v: s: s);
    };
  };
  mk = mkIntensional mint basting;
  mkR2 = mkIntensional mint (basting // { revision = "r2"; });

  madder = mk "whipstitch" { thread = "madder"; };
  madder' = mk "whipstitch" { thread = "madder"; };
  woad = mk "whipstitch" { thread = "woad"; };

  # Sealed values the encoder cannot produce: hand-built, sharing ONE base and overriding ONE key,
  # because Nix `==` compares values in name order with a pointer fast path — two independently
  # built records differ at `__functor` before any payload is reached.
  sealed = {
    name = "whipstitch";
    closure = { };
    fn = v: s: s;
    __functor = self: self.fn;
    __mint.unmintable = {
      reason = "a lambda in an identity position";
      ctor = "whipstitch";
    };
  };
  # Unmigrated values: no `__mint`; overridden the same way, and for the same reason.
  unmigrated = {
    name = "whipstitch";
    closure.thread = "madder";
    fn = v: s: s;
    __functor = self: self.fn;
  };
  sealedEq = a: b: conservativeEq (sealed // a) (sealed // b);
  decides = e: (builtins.tryEval e).success;
  # `//` copies of a construction: an extension, another construction's subject carried over, and an
  # operand rewritten in place. Each keeps the declared subject while changing the value.
  hemmed = madder // {
    hem = "blind";
  };
  rolled = madder // {
    hem = "rolled";
  };
in
{
  construct = [ "three-identity-regimes" ];
  check = asserts (
    # 1 — decided by the declared subject, keyed by nothing; the name decides nothing
    madder.name == woad.name
    && !(genAlgebra.isExact (identityOf madder))
    && regimeTagOf (identityOf madder) == "s"
    && conservativeEq madder madder'
    && !(conservativeEq madder woad)
    # 2 — the registry coordinate
    && madder.name == (mkR2 "whipstitch" { thread = "madder"; }).name
    && !(conservativeEq madder (mkR2 "whipstitch" { thread = "madder"; }))
    # 3 — the sealed regime compares every field: a refusal under `__id` or an ordinary key surfaces
    && regimeTagOf (identityOf sealed) == "s"
    && !(decides (
      sealedEq { __id = throw "identity: no mintable identity"; } {
        __id = throw "identity: no mintable identity";
      }
    ))
    && !(decides (sealedEq { zz = throw "plain"; } { zz = throw "plain"; }))
    && sealedEq { zz = "v"; } { zz = "v"; }
    && !(sealedEq { zz = "v"; } { zz = "w"; })
    # 4 — the search runner is retired (den-hoag-b7u1v): no key site outside the regime readers
    && !(genAlgebra ? search)
    # 5 — the unmigrated regime: same name, differing closure, refused by name
    && regimeTagOf (identityOf unmigrated) == "u"
    && !(decides (conservativeEq unmigrated (unmigrated // { closure.thread = "woad"; })))
    && conservativeEq unmigrated (unmigrated // { closure.thread = "madder"; })
    # 6 — a `//` copy of a construction is not the value its producer completed: refused by name,
    # never decided by the subject it carried over
    && !(decides (conservativeEq hemmed rolled))
    && !(decides (conservativeEq madder (woad // { inherit (madder) __mint; })))
    && !(decides (conservativeEq madder (madder // { args.thread = "woad"; })))
  );
}
