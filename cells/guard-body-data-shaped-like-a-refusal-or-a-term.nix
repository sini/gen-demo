# `guard-body-data-shaped-like-a-refusal-or-a-term` — den-hoag-s1ua7 / den-hoag-3nr2o. A guard body's
# data is recognised as a refusal or a term only by gen-algebra's own predicates: `{ welt.l.left = 1; }` is
# data and serves as written; the exact refusal shape refuses catchably; a record that spells
# `__bodyTerm` by hand, a forged `__mint`, and a `//` over a constructed term each refuse catchably,
# while the same position fires a term the formers built. What that refusal SAYS is the refusals row
# of the same name.
{
  asserts,
  s1ua7LeftData,
  s1ua7RealLit1Fires,
  s1ua7Refused,
}:
{
  construct = [ "guard-body-data-is-recognised-by-the-algebras-own-predicates" ];
  check = asserts (
    s1ua7LeftData == {
      welt.l.left = 1;
    }
    && s1ua7RealLit1Fires
    &&
      s1ua7Refused == {
        refusalShape = true;
        handSpelledTerm = true;
        forgedMint = true;
        rewrittenTerm = true;
      }
  );
}
