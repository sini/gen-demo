# `crossing-reads-its-own-supply` — through the hub's ONE mint, two weavers each define a private
# helper `dye` and bind one import that reads it: `linen` binds `warp`, `wool` binds `weft`. Both
# are linked into one fragment, in both orders, and closed: each import reads its OWN weaver's dye,
# where a later weaver's `dye` used to replace the earlier one. The control gives the helpers
# distinct names.
{
  asserts,
  genBind,
  inputs,
}:
let
  mint = inputs.gen.lib.substrate.identity.hashIdentity;
  x = genBind.crossing;
  ops = (x.mkOperations { hashIdentity = mint; }).value;
  jacquard = mint "loom" [ "name" ] (_: "jacquard");
  mark = x.mark.open;
  lit =
    v:
    x.binding.termed {
      term = x.term.lit v;
      inherit mark;
    };
  read =
    n:
    x.binding.termed {
      term = x.term.readCtx n [ ];
      inherit mark;
    };
  imp = {
    merge = "one";
    contract = x.contractTerm.any;
    required = true;
    sealed = false;
    origin = "selvage";
    satisfiedBy = null;
  };
  fragment =
    (ops.declare {
      imports = {
        warp = imp;
        weft = imp;
      };
      exports = { };
    } { kind = "cloth"; }).value;
  weaver =
    name: bindings:
    (ops.registerSupply {
      inherit bindings;
      proposals = { };
      origins = builtins.mapAttrs (_: _: "weavers/${name}.nix") bindings;
      valueIdentities = builtins.mapAttrs (
        n: _: mint "thread" [ "weaver" "name" ] (l: if l == "weaver" then name else n)
      ) bindings;
    }).value;
  adapter = {
    bindFormals = v: body: body // { bound = v; };
    bindArgEnv = null;
    wrapFn = null;
    wrapUnit = body: _: body;
    interpret = x.interpret;
    thunkBindings = null;
  };
  woven =
    order:
    let
      linked = builtins.foldl' (acc: r: (ops.link jacquard r acc).value) fragment order;
      closed = ops.close jacquard (builtins.foldl' (acc: r: acc // r.projection) { } order) {
        members = [ jacquard ];
      } adapter linked;
    in
    if x.isRefusal closed then closed.refusal.code else closed.value.bound;

  linen = weaver "linen" {
    warp = read "dye";
    dye = lit "indigo";
  };
  wool = weaver "wool" {
    weft = read "dye";
    dye = lit "madder";
  };
  woolOwnName = weaver "wool" {
    weft = read "woolDye";
    woolDye = lit "madder";
  };
  own = {
    warp = "indigo";
    weft = "madder";
  };
in
{
  construct = [ "crossing-reads-its-own-supply" ];
  check = asserts (
    woven [
      linen
      wool
    ] == own
    &&
      woven [
        wool
        linen
      ] == own
    &&
      woven [
        linen
        woolOwnName
      ] == own
  );
}
