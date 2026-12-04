# `warm-walk-reads-the-rebuild-where-getsuboptions-reaches-no-function` — den-hoag-2b0bx (ADR-0039,
# ADR-0034). A raw nixpkgs record whose `getSubOptions` is a functor set reaching no function (here it
# returns 5) states no declaration through that field. nixpkgs' value path never calls it: its
# declaration merge holds the record's rebuild over its own module set. The warm identity walk reads
# that rebuild, so the record is walked exactly where the unmodified record is walked: under gen's
# `attrsOf` (the element) and as a stripped `nullOr` (the module set at the position), an unmoved
# instance is served warm, equal to cold, and a moved identity is refused as over the unmodified
# `spool`. Before, the walk called the field and aborted uncatchably.
{
  asserts,
  genMerge,
  lib,
}:
let
  inherit (genMerge) evalModuleTree mkOption mkForce;
  gt = genMerge.types;
  t = lib.types;
  spoolMod =
    { config, ... }:
    {
      options.id_hash = mkOption { type = gt.str; };
      options.spool = mkOption {
        type = gt.str;
        default = "";
      };
      config.id_hash = "bobbin:" + builtins.hashString "sha256" config.spool;
    };
  spool = t.submodule spoolMod;
  reachesNoFunction = {
    __functor = _: 5;
  };
  # a record stating no nested roles, so the walk reads the module set it publishes
  strip = ty: ty // { nestedTypes = { }; };
  coldOf = mods: evalModuleTree { } mods;
  warmOf =
    base: edited:
    evalModuleTree {
      warmFrom = coldOf base;
      editedModules = edited;
    } (base ++ edited);
  # a minted instance in the base, so the warm walk is forced
  anchor = [
    { options.reel = mkOption { type = gt.attrsOf (gt.submodule spoolMod); }; }
    {
      _file = "anchor";
      config.reel.a.spool = "anchor";
    }
  ];
  # `hold` edits an unrelated option; `move` replaces the identity under test
  row =
    ty: v: v':
    let
      base = anchor ++ [
        { options.skein = mkOption { type = ty; }; }
        {
          _file = "base";
          config.skein = v;
        }
      ];
      pair =
        edit:
        let
          w = builtins.tryEval (builtins.deepSeq (warmOf base edit).config (warmOf base edit).config);
          c = builtins.tryEval (
            builtins.deepSeq (coldOf (base ++ edit)).config (coldOf (base ++ edit)).config
          );
        in
        {
          warm = w.success;
          cold = c.success;
          eq = w.success && c.success && builtins.toJSON w.value == builtins.toJSON c.value;
        };
    in
    {
      hold = pair [
        {
          _file = "other";
          options.other = mkOption { type = gt.str; };
          config.other = "o";
        }
      ];
      move = pair [
        {
          _file = "edit";
          config.skein = mkForce v';
        }
      ];
    };
  # walked: the unmoved instance is served warm, equal to cold; the moved identity is refused warm
  walked = {
    hold = {
      warm = true;
      cold = true;
      eq = true;
    };
    move = {
      warm = false;
      cold = true;
      eq = false;
    };
  };
  silk.spool = "silk";
  satin.spool = "satin";
  element = ty: row (gt.attrsOf ty) { a = silk; } { a = satin; };
  position = ty: row ty silk satin;
  stripped = strip (t.nullOr spool);
in
{
  construct = [ "warm-walk-reads-the-rebuild-where-getsuboptions-reaches-no-function" ];
  check = asserts (
    # the element under gen's `attrsOf` walks as the unmodified `spool` does
    element (spool // { getSubOptions = reachesNoFunction; }) == walked
    && element spool == walked
    # the module set at the position (a stripped `nullOr`) walks as the unmodified record does
    && position (stripped // { getSubOptions = reachesNoFunction; }) == walked
    && position stripped == walked
  );
}
