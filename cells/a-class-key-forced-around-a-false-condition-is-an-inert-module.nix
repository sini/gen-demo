# `a-class-key-forced-around-a-false-condition-is-an-inert-module`: a class key defined only as
# `mkForce (mkIf false m)` delivers a module, which defines nothing, so the class's evaluation serves its default.
# Beside a live definition the override still wins and the live one is dropped, as nixpkgs' `nullOr deferredModule`
# serves both. With a guard on the aspect, fired, the class value is the same. Before, gen-merge folded the class
# value's definitions a second time and refused all four ("no definitions after priority resolution"). The controls:
# a false condition alone delivers no module, and beside a live definition the live one is served.
{
  asserts,
  quietClassKey,
}:
{
  construct = [ "a-class-key-forced-around-a-false-condition-is-an-inert-module" ];
  check = asserts (
    quietClassKey == {
      plain = [ "default" ];
      besideLive = [ "default" ];
      guarded = [ "default" ];
      guardedBesideLive = [ "default" ];
      conditionOnly = "absent";
      conditionBesideLive = [ "live" ];
    }
  );
}
