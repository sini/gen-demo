# `an-open-childs-declaration-address-is-refused-and-its-value-served` — an-open-child-has-no-declaration-address. A
# `//` copy of gen's `submodule` whose `nests` states `declAt = true` reads its child's declaration address. Below an
# open root (nixpkgs' `attrsOf` over the copy, its merge overridden to itself, so the foreign merge folds each child),
# gen-merge's engine refuses that read: the child is folded once per call of the foreign merge, not once per key, so
# it has no address in this evaluation's graph. The twin copy that reads no address is served the child's value at the
# same position, and the stock `attrsOf` over the address-reading copy is the control: there the graph identifies the
# child, and the same read returns its address.
# Turns red if the open child's address read is served (an address forged for a child the graph never identified), or
# if the twin or the control stops being served.
{
  asserts,
  genMerge,
  lib,
}:
let
  gt = genMerge.types;
  np = lib.types;
  selvage = gt.submodule {
    options.pick = genMerge.mkOption {
      type = gt.int;
      default = 0;
    };
    options.marks = genMerge.mkOption {
      type = gt.listOf gt.anything;
      default = [ ];
    };
  };
  # a copy whose child entry marks its child: with the address it states it reads, or with a constant
  copyOf =
    extra: mark:
    gt.defineType (
      selvage
      // {
        nests =
          selvage.nests
          // extra
          // {
            entry = d: {
              imports = [ (selvage.nests.entry { inherit (d) file value; }) ];
              config.marks = [ (mark d) ];
            };
          };
      }
    );
  tracing = copyOf { declAt = true; } (d: d.declAt);
  plain = copyOf { } (_: "unread");
  # nixpkgs' mount of the copy, its merge overridden to itself: an open root
  open =
    a:
    a
    // {
      merge = loc: defs: a.merge loc defs;
      substSubModules = m: open (a.substSubModules m);
    };
  read =
    type:
    (genMerge.evalModuleTree { } [
      {
        options.hem = genMerge.mkOption { inherit type; };
        config.hem.gimp.pick = 3;
      }
    ]).config.hem;
  attempt = type: builtins.tryEval (builtins.deepSeq (read type) (read type));
in
{
  construct = [ "an-open-child-has-no-declaration-address" ];
  check = asserts (
    !(attempt (open (np.attrsOf tracing))).success
    &&
      attempt (open (np.attrsOf plain)) == {
        success = true;
        value.gimp = {
          pick = 3;
          marks = [ "unread" ];
        };
      }
    &&
      attempt (np.attrsOf tracing) == {
        success = true;
        value.gimp = {
          pick = 3;
          marks = [
            [
              "a:0"
              "hem"
              "gimp"
            ]
          ];
        };
      }
  );
}
