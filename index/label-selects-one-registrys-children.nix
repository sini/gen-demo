{
  title = "a selector matches a node by the label of its containment edge";
  adr = "0012";
  what = "`label-selects-one-registrys-children`: over a `selvage` host whose kind declares two entries producing `picot`, `edging` and `trim`, gen-select's `sel.containedAs \"edging\"` selects exactly the `edging` children where `sel.kind` of the `picot` kind selects both, reading the label through the scope context's `containedAs` accessor that its caller supplies from gen-scope's query; `child { parent = containedAs \"bolts\"; child = containedAs \"trim\"; }` reads a root's `mkRoots` label; `matching` answers the per-node filter's set; a context without the accessor is refused as label-blind, where no `containedAs` operator existed before";
}
