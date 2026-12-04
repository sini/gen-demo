# den-hoag-s1ua7 / den-hoag-3nr2o: guard bodies whose data is shaped like a refusal or a term, placed
# at an aspect position through the hub's gen-aspects and fired at `{ }`. The data rides under `welt`, a
# declared channel: an undeclared nested key holding a scalar is an orphan leaf in a guard body as in a
# static one.
{
  genAspects,
  genAlgebra,
  inputs,
  c141Place,
}:
let
  t = (genAlgebra.term inputs.gen.lib.substrate.identity.hashIdentity).term;
  gv = genAspects.mkGuardVocab { };
  fired =
    b:
    gv.applyGuard { }
      (c141Place { keySemantics.welt.category = "channel"; } {
        d = genAspects.guard genAspects.pred.always b;
      }).d;
  caught = b: !(builtins.tryEval (builtins.deepSeq (fired b) true)).success;
in
{
  s1ua7LeftData = fired { welt.l.left = 1; };
  # The control for the two mint entries below: the same position, the same term instance, a term the
  # formers built. It fires, so a `caught` there is the mint check and not the placement or the instance.
  s1ua7RealLit1Fires = !(caught { x = t.lit 1; });
  s1ua7Refused = {
    refusalShape = caught {
      welt.l.left = {
        code = "bogus";
        witness = { };
      };
    };
    handSpelledTerm = caught {
      x = {
        __bodyTerm = "Lit";
        value = 1;
      };
    };
    # A carried `__mint` that is not the mint of the record's own fields: a forged memo, and a `//`
    # over a constructed term.
    forgedMint = caught {
      x = {
        __bodyTerm = "Lit";
        value = 1;
        __mint = {
          minted = "forged";
        };
      };
    };
    rewrittenTerm = caught {
      x = t.lit 1 // {
        value = 2;
      };
    };
  };
}
