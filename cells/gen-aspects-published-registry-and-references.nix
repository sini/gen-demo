# `gen-aspects-published-registry-and-references` — gen-aspects' two published views over its one
# cnf-aware registry, read the way a framework reads them. One aspect tree: `selvage` carries a
# declared channel value holding `name` (the shape a shape-only walk reads as a nested aspect) and
# includes `placket` by value.
#
# - `facts.registry` names the two aspects and not the channel value, where `flatten` (no cnf) also
#   names `selvage/trim`: that difference is the control that the fixture discriminates. gen-delivery's
#   `project(...).aspects` is that same view.
# - `facts.references`, bound once as gen-prelude's `identifierOf`, resolves the by-value include and
#   the bare name to `placket`, exactly as the include position does (`includesOf.selvage`), and
#   refuses `placket` re-keyed to spell `selvage` (the key names a node, the stamp is `placket`'s).
#
# Red where the registry walks without the cnf, where `project` builds its registry by a second walk,
# or where the resolver accepts a stamp that is not the entry's.
{
  asserts,
  inputs,
  genAspects,
  genDelivery,
  genMerge,
}:
let
  prelude = inputs.gen.lib.roster.prelude;
  cnf = {
    nodeKinds = [ "spindle" ];
    keySemantics = {
      nixos.category = "class";
      trim.category = "channel";
    };
  };
  config =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        options.spindles = genMerge.mkOption {
          type = genMerge.types.attrsOf genMerge.types.raw;
          default = { };
        };
        config.spindles.bodkin.aspects = [ "selvage" ];
      }
      (
        { config, ... }:
        {
          config.aspects = {
            placket.nixos = { };
            selvage = {
              trim.name = "ric-rac";
              nixos = { };
              includes = [ config.aspects.placket ];
            };
          };
        }
      )
    ]).config;
  facts = genAspects.projectionFacts cnf config.aspects;
  resolve = prelude.identifierOf facts.references.options facts.references.registry;
  idOf =
    ref:
    let
      r = builtins.tryEval facts.nodeIdOf.${resolve "gen-demo" ref};
    in
    if r.success then r.value else "REFUSED";
  projected = genDelivery.project { selectNodes = v: v.spindles; } cnf config;
in
{
  construct = [ "gen-aspects-published-registry-and-references" ];
  check = asserts (
    builtins.attrNames facts.registry == [
      "placket"
      "selvage"
    ]
    # the control: a walk without the cnf reads the channel value as an aspect
    &&
      builtins.attrNames (genAspects.flatten config.aspects) == [
        "placket"
        "selvage"
        "selvage/trim"
      ]
    && builtins.attrNames projected.aspects == builtins.attrNames facts.registry
    && idOf config.aspects.placket == "placket"
    && idOf "placket" == "placket"
    && facts.includesOf.selvage == [ (idOf config.aspects.placket) ]
    && idOf (config.aspects.placket // { key = "selvage"; }) == "REFUSED"
  );
}
