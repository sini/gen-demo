# `a-value-an-element-rejects-is-refused-at-every-site` — den-hoag-qe1je, den-hoag-20hsc (ADR-0039). What an element's
# own `verify` rejects does not depend on where its container stands. A freeform type is folded by its own callable, and
# so is a declared nixpkgs container stating a `verify` of its own; neither reads the `verify` of a type below. In gen's
# own evaluation the value that callable built is now judged at the element's position: here through an option of a
# nixpkgs submodule, a member of a union, a coercion and a renamed container, at both sites, under a container `verify`
# that accepts everything. The passing values are served, a union passes on to a member that takes the value, names and
# unread neighbours ask nothing, and a `merge` an author replaced stays the fold. Red if either site drops the
# judgement: the 7 is served.
{
  asserts,
  genMerge,
  lib,
}:
let
  M = genMerge;
  T = M.types;
  np = lib.types;
  run = modules: (M.evalModuleTree { } modules).config;
  read =
    v:
    let
      r = builtins.tryEval (builtins.deepSeq v v);
    in
    if r.success then r.value else "REFUSED";
  port = T.int // {
    verify = v: if v == 7 then "a port refuses 7" else null;
  };
  service = np.submodule {
    options.port = lib.mkOption { type = port; };
    options.name = lib.mkOption {
      type = np.str;
      default = "web";
    };
  };
  # the same type as the freeform type, and as an option's under a container `verify` that accepts everything
  sites = [
    (
      type: v:
      run [
        { freeformType = type; }
        v
      ]
    )
    (
      type: v:
      (run [
        { options.o = M.mkOption { type = T.defineType (type // { verify = _: null; }); }; }
        { o = v; }
      ]).o
    )
  ];
  both = f: builtins.all f sites;
  shapes = [
    {
      type = np.attrsOf service;
      value = port: { web = { inherit port; }; };
      good.web = {
        port = 1;
        name = "web";
      };
    }
    {
      type = np.attrsOf (np.either port np.str);
      value = port: { web = port; };
      good.web = 1;
    }
    {
      type = np.attrsOf (np.coercedTo np.str lib.toInt port);
      value = port: { web = toString port; };
      good.web = 1;
    }
    {
      type = np.attrsOf port // {
        name = "settings";
      };
      value = port: { web = port; };
      good.web = 1;
    }
  ];
in
{
  construct = [ "a-value-an-element-rejects-is-refused-at-every-site" ];
  check = asserts (
    builtins.all (
      s: both (at: read (at s.type (s.value 7)) == "REFUSED" && read (at s.type (s.value 1)) == s.good)
    ) shapes
    # a later member takes the value
    && both (at: (at (np.attrsOf (np.either port np.int)) { web = 7; }).web == 7)
    # names and unread neighbours ask nothing
    && both (at: builtins.attrNames (at (np.attrsOf (np.either port np.str)) { web = 7; }) == [ "web" ])
    && both (at: (at (np.attrsOf service) { web.port = 7; }).web.name == "web")
    # the author's fold stays the fold
    && both (
      at:
      (at (np.attrsOf (np.either port np.str) // { merge = _: _: { web = 41; }; }) { web = 7; }).web == 41
    )
  );
}
