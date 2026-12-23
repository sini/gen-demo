# `a-lifted-class-mkif-is-delivered-under-its-static-label` — den-hoag-ciixa arm R. `spool` receives
# `welt`'s lifted `mkIf true` class value through the instance relation and the delivery: a terminal
# reads its marker (the functor module read `pkgs`) under the one label `/gen-demo/welt.nix, via option
# welt.nixos`, with no import level between. `reel`'s `mkIf false` delivers nothing. Red where the mint
# publishes the fired body as authored (gen-aspects 5f68de3): the `mkIf` is pushed down onto `imports`
# and the terminal refuses it.
{
  asserts,
  liftedLabelSpool,
  liftedLabelReel,
}:
{
  construct = [ "a-lifted-class-mkif-is-delivered-under-its-static-label" ];
  check = asserts (
    liftedLabelSpool == {
      marker = "welt-P";
      files = [ "/gen-demo/welt.nix, via option welt.nixos" ];
    }
    && liftedLabelReel.marker == "none"
  );
}
