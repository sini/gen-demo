# `caller-checked-door-forces-no-unrelated-attribute` — a-caller-checked-type-declared-twice-forces-no-unrelated-attribute,
# den-hoag-xsfn4. A published door closes a caller-checked gen record over the caller's check, owed relative to the
# base's own parameters (ADR-0039, THE MEET). The closure asked membership in the base first, and membership forced the
# base's merge of the value whole: a gen `raw` with a caller's check, through `mkOptionType` and declared twice in
# nixpkgs' `lib.evalModules`, aborted on a value whose `boom` attribute neither `raw` nor the check reads, where
# nixpkgs' own `addCheck` of the same base and check serves it. The served value stands beside its clean twin and a
# value the check rejects, so a closure refusing everything cannot pass, and neither can one serving everything.
{
  asserts,
  genMerge,
  lib,
}:
let
  tagged = v: builtins.isAttrs v && v ? tag;
  reel = genMerge.mkOptionType (
    genMerge.types.raw // { check = v: genMerge.types.raw.check v && tagged v; }
  );
  twin = lib.types.addCheck lib.types.raw tagged;
  names =
    type: v:
    builtins.tryEval (
      builtins.attrNames
        (lib.evalModules {
          modules = [
            { options.reel = lib.mkOption { inherit type; }; }
            { options.reel = lib.mkOption { inherit type; }; }
            { reel = v; }
          ];
        }).config.reel
    );
  served =
    type: v:
    names type v == {
      success = true;
      value = [
        "boom"
        "tag"
      ];
    };
  refused = type: v: !(names type v).success;
  boom = abort "caller-checked-door-forces-no-unrelated-attribute: an unrelated attribute was forced";
in
{
  construct = [ "a-caller-checked-type-declared-twice-forces-no-unrelated-attribute" ];
  check = asserts (
    served twin {
      tag = "ok";
      inherit boom;
    }
    && served reel {
      tag = "ok";
      boom = 1;
    }
    && refused reel { boom = 1; }
    && served reel {
      tag = "ok";
      inherit boom;
    }
  );
}
