# `crossing-plain-value-is-asserted` — through the hub's ONE mint, a weaver binds the import
# `bobbin` to a plain function. Nix cannot say what an unevaluated value will read, so its empty
# demand set is the caller's word: the crossing links, carries `ASSERTED` rather than `EXACT`, and
# `linked` (the licence to evaluate the loom alone) is not shown. The control binds a `lit` term,
# which is forced when built: it is `EXACT` and `linked` is shown.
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

  woven =
    binding:
    let
      reg =
        (ops.registerSupply {
          bindings.bobbin = binding;
          proposals = { };
          origins.bobbin = "weavers/linen.nix";
          valueIdentities.bobbin = mint "thread" [ "name" ] (_: "linen");
        }).value;
      linked = ops.link jacquard reg fragment;
      nodes = builtins.attrValues linked.value.nodes;
    in
    {
      links = x.isOk linked;
      marks = map (n: n.deltaExact) nodes;
      shown = x.linked {
        unit = jacquard;
        crossings = nodes;
        projection = reg.projection;
      };
    };

  plain = woven (
    x.binding.plain {
      value = thread: "${thread}-spun";
      mark = x.mark.open;
    }
  );
  literal = woven (
    x.binding.termed {
      term = x.term.lit "linen";
      mark = x.mark.open;
    }
  );
in
{
  construct = [ "crossing-plain-value-is-asserted" ];
  check = asserts (
    plain == {
      links = true;
      marks = [ "ASSERTED" ];
      shown = false;
    }
    &&
      literal == {
        links = true;
        marks = [ "EXACT" ];
        shown = true;
      }
  );
}
