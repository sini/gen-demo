# `declared-door-refuses-a-when-target-unforced` — den-hoag-f77c8 U1b. gen-select's `declaredOnly` is
# the door for selectors over declared structure: it walks the selector's tree once against a closed
# allow-list and returns the selector unchanged, or refuses by name. A `when` target and an `attrs`
# target are refused with a live plant inside, unforced: the plants are `abort`s, which `tryEval`
# cannot catch, so a door that applied the `when` closure or read the `attrs` value would take the
# whole check down instead of answering. The door's refusal is a `throw`, caught here.
#
# Red before the door: gen-select exported no `declaredOnly`, and matching a `when` target applies
# its closure. Live control: an allow-listed selector, nested, comes back unchanged; and the same
# `when` target, matched, is not refused by the door but applied.
{
  asserts,
  genMerge,
  genSelect,
  inputs,
}:
let
  sel = genSelect;
  schema = inputs.gen.lib.substrate.schema;
  kindTree =
    (genMerge.evalModuleTree { } [
      { options.schema = schema.mkSchemaOption { }; }
      { config.schema.picot = { }; }
    ]).config.schema;
  door = s: builtins.seq (sel.declaredOnly s) true;
  refused = v: !(builtins.tryEval v).success;
  allowed = sel.anyOf [
    (sel.kind kindTree.picot)
    (sel.child {
      parent = sel.containedAs "bolts";
      child = sel.not (sel.has sel.star);
    })
  ];
  ctx = {
    data = _: { };
    parent = _: null;
    children = _: [ ];
    ancestors = _: [ ];
    siblings = _: [ ];
  };
in
{
  construct = [ "declared-door-refuses-a-when-target-unforced" ];
  check = asserts (
    refused (door (sel.when (_: _: abort "gen-demo: PLANT, the door applied a when closure")))
    && refused (
      door (
        sel.anyOf [
          (sel.kind kindTree.picot)
          (sel.when (_: _: abort "gen-demo: PLANT, the door applied a when closure"))
        ]
      )
    )
    && refused (door (sel.attrs { x = abort "gen-demo: PLANT, the door read an attrs value"; }))
    && sel.declaredOnly allowed == allowed
    # the control: matching applies a `when` closure the door would refuse
    && sel.matches (sel.when (_: _: true)) "a" ctx
  );
}
