# `crossing-gate-gives-the-selected-value` — through the hub's ONE mint, a loom gates three weaves,
# `plain`, `twill` and `satin`. `plain` holds the bobbin `linen` and `twill` the bobbin `wool`;
# `satin` leaves it open. `close` gives the bobbin of the weave the select names, whichever order the
# weaves are listed in. A bobbin `silk` linked beside the gate is decided for that weave too: it
# fills `satin`, and `plain` and `twill` refuse it `import-already-filled`. Red while the value
# came from the last weave listed that held one, and while the gate's value beat the link silently.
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

  open =
    (ops.declare {
      imports.bobbin = {
        merge = "one";
        contract = x.contractTerm.any;
        required = false;
        sealed = false;
        origin = "selvage";
        satisfiedBy = null;
      };
      exports = { };
    } { }).value;
  weaver =
    name:
    (ops.registerSupply {
      bindings.bobbin = x.binding.plain {
        value = name;
        mark = x.mark.open;
      };
      proposals = { };
      origins.bobbin = "weavers/${name}.nix";
      valueIdentities.bobbin = mint "thread" [ "name" ] (_: name);
    }).value;
  link = name: onto: (ops.link jacquard (weaver name) onto).value;
  branches = {
    plain = link "linen" open;
    twill = link "wool" open;
    satin = open;
  };
  listed = [
    "plain"
    "twill"
    "satin"
  ];
  reversed = [
    "satin"
    "twill"
    "plain"
  ];
  loom =
    enum: select:
    (ops.gate {
      inherit enum branches;
      select = x.selectTerm.literal select;
    }).value;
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
      r = ops.close jacquard { } { members = [ ]; } shuttle gate;
    in
    if x.isOk r then r.value.body.bound.bobbin or null else r.refusal.code;
  filled = [
    "plain"
    "twill"
  ];
in
{
  construct = [ "a-gate-gives-the-selected-branchs-value" ];
  check = asserts (
    map (k: bobbinOf (loom listed k)) filled == [
      "linen"
      "wool"
    ]
    &&
      map (k: bobbinOf (loom reversed k)) filled == [
        "linen"
        "wool"
      ]
    &&
      map (k: bobbinOf (link "silk" (loom listed k))) listed == [
        "import-already-filled"
        "import-already-filled"
        "silk"
      ]
    # control: each weave closed alone, without a gate
    && bobbinOf branches.plain == "linen"
    && bobbinOf branches.twill == "wool"
  );
}
