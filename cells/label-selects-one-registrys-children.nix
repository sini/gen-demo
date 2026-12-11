# `label-selects-one-registrys-children` — den-hoag-f77c8 U1b. Over U1a's two-label host (a `selvage`
# kind declaring two entries, `edging` and `trim`, both producing `picot`), gen-select's
# `sel.containedAs "edging"` selects exactly the `edging` children, where `sel.kind` of the `picot`
# kind selects both registries. The label is read through the scope context's `containedAs`
# accessor, which the caller supplies from gen-scope's query (`containedAs = genScope.containedAs
# ev`, as `childrenIds` is); no record field is read. `matching`, the set form, answers what the
# per-node filter answers, deciding each (kind, label) path once.
#
# Red before the operator: gen-select had no `containedAs` constructor, and a hand-built
# `{ __sel = "containedAs"; }` was refused as an unknown tag. Live control: the same context without
# the accessor is refused as label-blind, and answers `sel.kind` unchanged.
{
  asserts,
  genMerge,
  genScope,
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
      { config.schema.selvage = { }; }
    ]).config.schema;
  picotsOf = label: _: id: {
    "picot:${label}@${id}" = {
      decls = { };
    };
  };
  ev = genScope.eval { } { children = _: _: { }; } (
    genScope.mkRoots {
      kinds = genScope.mkKinds [
        (genScope.mkKind { kindValue = kindTree.picot; } "picot")
        (genScope.mkKind {
          below = [ "picot" ];
          kindValue = kindTree.selvage;
          spawns.edging = {
            produced = "picot";
            builder = picotsOf "edging";
          };
          spawns.trim = {
            produced = "picot";
            builder = picotsOf "trim";
          };
        } "selvage")
      ];
      parentGraph = genScope.graph.overlay (genScope.graph.node "lace") (genScope.graph.node "fringe");
      kindById = {
        lace = "selvage";
        fringe = "selvage";
      };
      containedAs.lace = "bolts";
    }
  );
  ids = ev.allNodeIds;
  ctxOf =
    extra:
    sel.adapters.scope.mkContext (
      {
        inherit (ev) node;
        childrenIds = genScope.childrenIds ev;
        entryFor = id: ev.node id;
      }
      // extra
    );
  ctx = ctxOf { containedAs = genScope.containedAs ev; };
  blind = ctxOf { };
  perNode = s: builtins.filter (id: sel.matches s id ctx) ids;
  sorted = builtins.sort builtins.lessThan;
  edging = sel.containedAs "edging";
  boltsTrim = sel.child {
    parent = sel.containedAs "bolts";
    child = sel.containedAs "trim";
  };
  refused = v: !(builtins.tryEval (builtins.deepSeq v v)).success;
in
{
  construct = [ "label-selects-one-registrys-children" ];
  check = asserts (
    sorted (sel.matching edging ctx ids) == [
      "picot:edging@fringe"
      "picot:edging@lace"
    ]
    && sel.matching edging ctx ids == perNode edging
    &&
      sorted (sel.matching (sel.kind kindTree.picot) ctx ids) == [
        "picot:edging@fringe"
        "picot:edging@lace"
        "picot:trim@fringe"
        "picot:trim@lace"
      ]
    # the root label: only the `bolts` root's `trim` child, not the unlabelled root's
    && sel.matching boltsTrim ctx ids == [ "picot:trim@lace" ]
    && sel.matching boltsTrim ctx ids == perNode boltsTrim
    && refused (sel.matches edging "picot:edging@lace" blind)
    && sel.matches (sel.kind kindTree.picot) "picot:edging@lace" blind
  );
}
