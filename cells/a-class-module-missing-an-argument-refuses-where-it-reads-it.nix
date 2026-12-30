# `a-class-module-missing-an-argument-refuses-where-it-reads-it` — `chalk` is declared an
# argument (`nodeKinds.chalk = false`) and nobody supplies one. The class module of `hem` names it: it is
# delivered, so `stitches`, which does not read it, holds `hem`; `hue`, which does, refuses (its text is the
# refusal row of the same name). The function of `hem.includes` names it too and gives nothing, and `seam`
# is served beside them. Red where such a module is dropped in silence (`stitches` is `[ "seam" ]` and there is no
# `hue`), and where the inline part is refused or served.
{ asserts, classArgumentAbsent }:
{
  construct = [ "a-class-module-missing-an-argument-refuses-where-it-reads-it" ];
  check = asserts (
    builtins.all (
      faille:
      builtins.sort builtins.lessThan faille.stitches == [
        "hem"
        "seam"
      ]
      && faille ? hue
      && !(builtins.tryEval faille.hue).success
    ) (builtins.attrValues classArgumentAbsent)
  );
}
