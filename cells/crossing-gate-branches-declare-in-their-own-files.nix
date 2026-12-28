# `crossing-gate-branches-declare-in-their-own-files` — through the hub's ONE mint, a loom gates two
# weaves, `plain` and `twill`, and each declares the same thread, `linen`, for its bobbin in its own
# file. The weaves are alternatives, never compared with each other: the gate is built, and `close`
# gives the bobbin the selected weave wrote. Control: the two declarations meeting in ONE cloth, by
# `merge`, are still refused `crossing-origin-conflict`. Red while the gate refused the two weaves
# under that name, whichever was selected.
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

  weaves = [
    "plain"
    "twill"
  ];
  # The weave `name` with the thread `linen` on its bobbin, declared in the weave's own file.
  weave =
    name:
    (ops.link jacquard
      (ops.registerSupply {
        bindings.bobbin = x.binding.plain {
          value = "linen for ${name}";
          mark = x.mark.open;
        };
        proposals = { };
        origins.bobbin = "weaves/${name}.nix";
        valueIdentities.bobbin = mint "thread" [ "name" ] (_: "linen");
      }).value
      (ops.declare {
        imports.bobbin = {
          merge = "one";
          contract = x.contractTerm.any;
          required = true;
          sealed = false;
          origin = "selvage";
          satisfiedBy = null;
        };
        exports = { };
      } { }).value
    ).value;
  loom =
    select:
    ops.gate {
      enum = weaves;
      select = x.selectTerm.literal select;
      branches = builtins.listToAttrs (
        map (name: {
          inherit name;
          value = weave name;
        }) weaves
      );
    };
  shuttle = {
    bindFormals = vals: body: body // { bound = vals; };
    bindArgEnv = vals: { argEnv = vals; };
    wrapFn = f: { wrapFnOf = f; };
    wrapUnit = body: units: { inherit body units; };
    interpret = x.interpret;
    thunkBindings = null;
  };
  bobbinOf =
    gate:
    let
      r = if x.isOk gate then ops.close jacquard { } { members = [ ]; } shuttle gate.value else gate;
    in
    if x.isOk r then r.value.body.bound.bobbin or null else r.refusal.code;
  merged = ops.merge (weave "plain") (weave "twill");
in
{
  construct = [ "a-gates-branches-declare-one-value-in-their-own-files" ];
  check = asserts (
    map (k: bobbinOf (loom k)) weaves == [
      "linen for plain"
      "linen for twill"
    ]
    && x.isRefusal merged
    && merged.refusal.code == "crossing-origin-conflict"
  );
}
