# `a-class-key-function-is-classified-by-the-coordinates-it-reads` — an open class module and `_:` at
# a class key are served at every thimble, the open one with no bobbin; a fired body's
# `{ bobbin ? null, ... }:` at a class key is delivered with each thimble's own bobbin and with its
# default at `faille`; an open class module merges with a `{ config, pkgs, ... }:` one written to the
# same aspect's class key, both delivered at every thimble. Before, gen-rules refused all three by name as neither a module function of
# `cnf.moduleArgs` nor a closure over declared coordinates.

{
  asserts,
  classKeyOpen,
  classKeyBareArg,
  classKeyDefaulted,
  classKeyOpenBesideModule,
  classKeyOpenBesideClosure,
}:

{
  construct = [ "a-class-key-function-is-classified-by-the-coordinates-it-reads" ];
  check = asserts (
    classKeyOpen == {
      pewter = [ "hem" ];
      damask = [ "hem" ];
      faille = [ "hem" ];
    }
    &&
      classKeyBareArg == {
        pewter = [ "selvage" ];
        damask = [ "selvage" ];
        faille = [ "selvage" ];
      }
    &&
      classKeyDefaulted == {
        pewter = [ "w-spool" ];
        damask = [ "w-reel" ];
        faille = [ "w-none" ];
      }
    &&
      classKeyOpenBesideModule == {
        pewter = [
          "zen-loom"
          "zen-open"
        ];
        damask = [
          "zen-loom"
          "zen-open"
        ];
        faille = [
          "zen-loom"
          "zen-open"
        ];
      }
    &&
      classKeyOpenBesideClosure == {
        pewter = [
          "zen-open"
          "zen-pewter-loom"
        ];
        damask = [
          "zen-open"
          "zen-damask-loom"
        ];
        faille = [
          "zen-open"
          "zen-faille-loom"
        ];
      }
  );
}
