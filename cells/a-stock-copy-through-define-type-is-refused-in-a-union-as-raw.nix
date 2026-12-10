# `a-stock-copy-through-define-type-is-refused-in-a-union-as-raw` — den-hoag-77lzx (ADR-0039). A stock `attrsOf` of a
# gen submodule, and a stock submodule, are copied with a `check` and a `verify` and so state no gen relation: they are
# stock-owned. Each copy is completed through `types.defineType` and declared in nixpkgs' own `lib.evalModules`, inside
# nixpkgs' `either` and at the root. Inside the union nixpkgs refuses the copy raw, and the door's return is refused
# with it: its own check states the coherence the copy declared. At the root, where nixpkgs serves the copy raw, the
# door serves the same value. Red if `defineType` hands a stock record back stating gen's constant coherence: the union
# declaration is then served where nixpkgs refuses the copy.
{
  asserts,
  genMerge,
  lib,
}:
let
  M = genMerge;
  T = M.types;
  np = lib.types;
  gs = T.submodule {
    options.a = M.mkOption {
      type = T.int;
      default = 0;
    };
    options.b = M.mkOption {
      type = T.int;
      default = 0;
    };
  };
  ns = np.submodule {
    options.a = lib.mkOption {
      type = np.int;
      default = 0;
    };
    options.b = lib.mkOption {
      type = np.int;
      default = 0;
    };
  };
  # a number judged at any depth: the check refuses 3, the verify rejects 2
  hasN =
    n: v:
    v == n
    || builtins.isAttrs v && builtins.any (hasN n) (builtins.attrValues v)
    || builtins.isList v && builtins.any (hasN n) v;
  copy =
    t:
    t
    // {
      check = v: t.check v && !(hasN 3 v);
      verify = v: if hasN 2 v then "a stock copy rejects 2" else null;
    };
  read =
    ty: v:
    let
      x =
        (lib.evalModules {
          modules = [
            { options.placket = lib.mkOption { type = ty; }; }
            { placket = v; }
          ];
        }).config.placket;
      r = builtins.tryEval (builtins.deepSeq x x);
    in
    if r.success then r.value else "REFUSED";
  union = ty: np.either ty np.str;
  judged =
    c: w: s:
    read (union (T.defineType (copy c))) w == "REFUSED"
    && read (union (copy c)) w == "REFUSED"
    && read (T.defineType (copy c)) w == s
    && read (copy c) w == s;
in
{
  construct = [ "a-stock-copy-through-define-type-is-refused-in-a-union-as-raw" ];
  check = asserts (
    judged (np.attrsOf gs)
      {
        n.a = 1;
      }
      {
        n = {
          a = 1;
          b = 0;
        };
      }
    && judged ns { a = 1; } {
      a = 1;
      b = 0;
    }
  );
}
