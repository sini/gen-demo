# ── A COORDINATE SUPPLIED AT A LATER PASS WITHDRAWS WHAT ITS ABSENCE GAVE ──
# `tack` holds where no `lining` is supplied. Pass 1 has none, so `tack` fires. Pass 2 supplies one and
# resubmits pass 1's declarations, as `prior` requires. The absent read is in the program as a negated
# atom named by `suppliedFact`, so pass 2 answers as one pass over the final context does: no `tack`.
{
  genProgram,
  genAlgebra,
  inputs,
}:
let
  T = genAlgebra.term inputs.gen.lib.substrate.identity.hashIdentity;
  inherit (T.term)
    always
    has
    lit
    not
    ;
  lcwBody = genProgram.body {
    name = "tack";
    declared = [ "lining" ];
    clauses = [
      {
        ctor = "member";
        kind = "stitch";
        when = not (has "lining");
        payload.n = lit 1;
      }
    ];
  };
  lcwAtom = head: {
    inherit head;
    relata = [ ];
  };
  lcwFire =
    context:
    (genProgram.instanceDeclarations
      {
        fact = v: lcwAtom "stitch:${v.policy}@${v.at}";
        abnormal = { policy, at }: lcwAtom "ab:${policy}@${at}";
        suppliedFact = { name, at }: lcwAtom "supplied:${name}@${at}";
      }
      [
        {
          body = lcwBody;
          inherit context;
          at = "bodice";
          when = always;
          sources.lining = "lining:bodice";
        }
      ]
    ).declarations;
  lcwSolve =
    prior: complete: declarations:
    genProgram.model {
      program = genProgram.program [ ] declarations;
      interpretation = [ ];
      inherit complete prior;
    };
  lcwNone = lcwFire { };
  lcwLined = lcwFire { lining = "silk"; };
  lcwFirst = lcwSolve null false lcwNone;
  lcwAnswer = m: (m.resolve "stitch:tack@bodice").included;
in
{
  lcwRead = {
    passOneFlag = (lcwFirst.resolve "stitch:tack@bodice").flag;
    supplied = lcwAnswer (lcwSolve lcwFirst true (lcwNone ++ lcwLined));
    onePass = lcwAnswer (lcwSolve null true lcwLined);
    # the control: the coordinate never arrives, and the conclusion stands
    neverSupplied = lcwAnswer (lcwSolve lcwFirst true (lcwNone ++ lcwNone));
  };
}
