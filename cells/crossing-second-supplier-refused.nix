# `crossing-second-supplier-refused` — through the hub's ONE mint, weavers `linen` and `wool`
# both offer `bobbin` to one fragment. An import takes one supplier: under `one` the second offer
# is refused `import-already-filled` in both orders and both weavers are named, where the later
# offer used to be dropped silently; under `concat`, which can be declared but is not built,
# `merge-policy-not-built`. `linen` linked twice is one declaration and links; `linen` alone under
# `concat` links.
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
    merge:
    (ops.declare {
      imports.bobbin = {
        inherit merge;
        contract = x.contractTerm.any;
        required = true;
        sealed = false;
        origin = "selvage";
        satisfiedBy = null;
      };
      exports = { };
    } { kind = "cloth"; }).value;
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
  linen = weaver "linen";
  wool = weaver "wool";

  woven =
    merge: order:
    let
      r = builtins.foldl' (acc: s: if x.isRefusal acc then acc else ops.link jacquard s acc.value) {
        value = fragment merge;
      } order;
    in
    if x.isRefusal r then
      {
        inherit (r.refusal) code;
        origins = map (w: w.origins) r.refusal.witness;
      }
    else
      builtins.length r.value.crossings;
in
{
  construct = [ "crossing-second-supplier-refused" ];
  check = asserts (
    woven "one" [
      linen
      wool
    ] == {
      code = "import-already-filled";
      origins = [
        [
          "weavers/linen.nix"
          "weavers/wool.nix"
        ]
      ];
    }
    &&
      woven "one" [
        wool
        linen
      ] == {
        code = "import-already-filled";
        origins = [
          [
            "weavers/wool.nix"
            "weavers/linen.nix"
          ]
        ];
      }
    &&
      (woven "concat" [
        linen
        wool
      ]).code or null == "merge-policy-not-built"
    &&
      woven "one" [
        linen
        linen
      ] == 1
    && woven "concat" [ linen ] == 1
  );
}
