# `crossing-conflicting-sources-refused` — through the hub's ONE mint, one written offer of `bobbin`
# reaches a loom twice, once with its mark open and once at the floor. Uniting the two would keep one
# record and forget the other, so `merge` refuses the pair in both orders and `link` refuses the
# second offer, `crossing-origin-conflict`, naming what differs. Controls: the offer made twice
# alike is one crossing. Red while the pair was united and one mark was dropped silently.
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

  fragment =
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
    } { kind = "cloth"; }).value;
  # One written binding: every call shares its identity, its origin and its position.
  linen =
    mark:
    (ops.registerSupply {
      bindings.bobbin = x.binding.plain {
        value = "linen";
        inherit mark;
      };
      proposals = { };
      origins.bobbin = "weavers/linen.nix";
      valueIdentities.bobbin = mint "thread" [ "name" ] (_: "linen");
    }).value;
  open = linen x.mark.open;
  floor = linen x.mark.floor;
  link = offer: onto: ops.link jacquard offer onto;
  linked = offer: (link offer fragment).value;

  outcome =
    r:
    if x.isRefusal r then
      {
        inherit (r.refusal) code;
        differs = map (w: w.differs or null) r.refusal.witness;
      }
    else
      builtins.length (builtins.attrNames r.value.nodes);
  conflict = {
    code = "crossing-origin-conflict";
    differs = [ [ "mark" ] ];
  };
in
{
  construct = [ "crossing-conflicting-sources-refused" ];
  check = asserts (
    outcome (ops.merge (linked open) (linked floor)) == conflict
    && outcome (ops.merge (linked floor) (linked open)) == conflict
    && outcome (link floor (linked open)) == conflict
    && outcome (ops.merge (linked open) (linked open)) == 1
    && outcome (link open (linked open)) == 1
  );
}
