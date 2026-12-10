# `a-derived-stock-owned-copy-meets-nixpkgs-guard` — den-hoag-8irpj (ADR-0039). A stock container of a gen
# submodule, copied `// { check; verify }`, is stock-owned: `genMerge.deriveType` over it states the incoherence the
# copy declared. Mounted in nixpkgs' `lib.evalModules`, the derivation is refused where nixpkgs refuses the copy raw:
# a stock union at the root, and a stock `attrsOf` inside a stock union. Each refusal is catchable. The control: the
# same two derivations over the stock containers WITHOUT the copy serve the definition evaluated, so the refusal is
# the copy's, not the derivation's.
# Red if the door states gen's constant coherence over a stock-owned record: both derivations are then served.
{
  asserts,
  genMerge,
  lib,
}:
let
  np = lib.types;
  g = genMerge.types;
  heddle = g.submodule {
    options.a = genMerge.mkOption {
      type = g.int;
      default = 0;
    };
  };
  copy =
    t:
    t
    // {
      check = v: t.check v && !(builtins.isAttrs v && (v.a or null) == 3);
      verify = _: null;
    };
  derive = t: genMerge.deriveType { } "a-derived-stock-owned-copy-meets-nixpkgs-guard" t;
  read =
    t: v:
    builtins.tryEval (
      let
        x =
          (lib.evalModules {
            modules = [
              { options.x = lib.mkOption { type = t; }; }
              { x = v; }
            ];
          }).config.x;
      in
      builtins.deepSeq x x
    );
  refused = t: v: !(read t v).success;
  served =
    t: v: want:
    let
      r = read t v;
    in
    r.success && r.value == want;
  union = np.either heddle np.str;
  ten = np.attrsOf heddle;
in
{
  construct = [ "a-derived-stock-owned-copy-meets-nixpkgs-guard" ];
  check = asserts (
    refused (copy union) { a = 1; }
    && refused (derive (copy union)) { a = 1; }
    && refused (np.either (copy ten) np.str) { n.a = 1; }
    && refused (np.either (derive (copy ten)) np.str) { n.a = 1; }
    && served (derive union) { a = 1; } { a = 1; }
    && served (np.either (derive ten) np.str) { n.a = 1; } { n.a = 1; }
  );
}
