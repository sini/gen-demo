# ── `override` REFUSES A REPLACEMENT THAT KEEPS THE ORIGINAL'S IDENTITY ──
# A rule is suppressed by identity, so a replacement called what the original is called would
# suppress itself too and no rule would fire. The control gives it a name of its own and it fires.
{ genDispatch }:
let
  osiRule =
    identity: side:
    genDispatch.mkProduction { inherit identity; } { } (
      _id: _ctx: [
        {
          __action = "hem";
          inherit side;
        }
      ]
    );
  osiOriginal = osiRule "hem" "left";
  osiOverride =
    replacement:
    genDispatch.override {
      original = osiOriginal;
      inherit replacement;
    };
in
{
  osiRead = {
    sameIdentityRefused = !(builtins.tryEval (osiOverride (osiRule "hem" "right"))).success;
    ownIdentityFires =
      map (a: a.side)
        (genDispatch.dispatch { } {
          rules = [
            osiOriginal
            (osiOverride (osiRule "hem-right" "right"))
          ];
          id = null;
          context = { };
          match = genDispatch.fromFunctionMatch;
          classify = _: "hem";
          groupOrder = [ "hem" ];
        }).actions.hem;
  };
}
