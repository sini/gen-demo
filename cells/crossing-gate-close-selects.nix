# `crossing-gate-close-selects` — a gate with several branches, through the hub's ONE mint. A loom
# declares three weaves, `plain`, `twill` and `satin`, as the branches of one gate; each weave
# imports its own warp. The gate's interface is the union of the three imports whichever weave is
# selected, and `close` resolves the select first and delivers the selected weave's body alone. A
# select outside the enum is refused by name, carrying the key it was given. Red while `close`
# counted every branch's body before reading the select: every gate with two or more branches was
# refused `close-body-count`, whatever it selected.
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
    "satin"
  ];
  weave =
    name:
    (ops.declare {
      imports."${name}Warp" = {
        merge = "one";
        contract = x.contractTerm.any;
        required = false;
        sealed = false;
        origin = "weaves/${name}.nix";
        satisfiedBy = null;
      };
      exports = { };
    } { pattern = name; }).value;
  loom =
    select:
    (ops.gate {
      enum = weaves;
      inherit select;
      branches = builtins.listToAttrs (
        map (name: {
          inherit name;
          value = weave name;
        }) weaves
      );
    }).value;
  shuttle = {
    bindFormals = vals: body: body // { bound = vals; };
    bindArgEnv = vals: { argEnv = vals; };
    wrapFn = f: { wrapFnOf = f; };
    wrapUnit = body: units: { inherit body units; };
    interpret = x.interpret;
    thunkBindings = null;
  };
  closed = select: ops.close jacquard { } { members = [ ]; } shuttle (loom select);
  outcome =
    r:
    if x.isOk r then
      r.value.body.pattern
    else
      {
        inherit (r.refusal) code;
        actual = r.refusal.witness.actual or null;
      };
in
{
  construct = [ "a-gate-closes-on-the-branch-its-select-names" ];
  check = asserts (
    builtins.attrNames (loom (x.selectTerm.literal "twill")).signature.imports == [
      "plainWarp"
      "satinWarp"
      "twillWarp"
    ]
    && map (k: outcome (closed (x.selectTerm.literal k))) weaves == weaves
    &&
      outcome (closed (x.selectTerm.literal "brocade")) == {
        code = "gate-select-outside-enum";
        actual = "brocade";
      }
  );
}
