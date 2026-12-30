# `shared-namespace-round-trip`: a-shared-namespace-keeps-every-entry. One flake publishes a namespace with an aspect, a shared class and a shared kind, a second imports and extends
# it and publishes it again, a third reads the result. Red if an aspect, the class or the kind is missing at the end, if an entry
# added to a published aspect with `//` is not refused, or if an aspect called `classes` is served without its content.
{
  asserts,
  genAspects,
  genMerge,
}:
let
  schema = genAspects.mkAspectSchema { keySemantics.nixos.category = "class"; };
  tree =
    from: module:
    (genMerge.evalModuleTree { } [
      { options.schema = schema.schemaOption; }
      (schema.mkAspectModule { })
      (schema.mkNamespace {
        name = "tools";
        inherit from;
      })
      module
    ]).config;
  names = c: builtins.attrNames (genAspects.flatten c.namespace.tools.aspects);
  refused = v: !(builtins.tryEval (builtins.deepSeq v v)).success;

  publisher = tree [ ] {
    tools.editor.nixos.text = "editor";
    namespace.tools.classes.container.description = "Box";
    namespace.tools.schema.entity = { };
  };
  middle = tree [ publisher.tools ] { tools.shell.includes = [ "editor" ]; };
  reader = tree [ middle.tools ] { };

  edited = publisher.tools // {
    editor = publisher.tools.editor // {
      extra.nixos.text = "added by hand";
    };
  };
in
{
  construct = [ "a-shared-namespace-keeps-every-entry" ];
  check = asserts (
    names reader == [
      "editor"
      "shell"
    ]
    && reader.tools.classes.container.description == "Box"
    && reader.tools.schema ? entity
    && refused (names (tree [ edited ] { }))
    && refused (names (tree [ ] { tools.classes.nixos.text = "an aspect"; }))
  );
}
