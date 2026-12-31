{
  asserts,
  inputs,
  genAspects,
  genAlgebra,
  genDelivery,
  genMerge,
  lib,
}:
let
  b = builtins;
  A = genAspects;
  M = genMerge;
  T = genAlgebra.term inputs.gen.lib.substrate.identity.hashIdentity;
  id = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  read =
    both:
    let
      site =
        (T.refId {
          declared = {
            site = "pattern";
            reads = [ "loom" ];
          };
        }).right;
      d = {
        nodes.g = A.guard (A.pred.has "loom") (T.term.ref site);
        ref =
          {
            id,
            context,
            sources,
            captured,
          }:
          if id != site then
            {
              right = {
                output = captured context;
                scope = { };
              };
            }
          else
            let
              child =
                i:
                (T.refId {
                  nested = {
                    outer = id;
                    sources = { inherit (sources) loom; };
                    position = [
                      "includes"
                      i
                      "sub"
                    ];
                    reads = [ "bobbin" ];
                  };
                }).right;
              ink = i: {
                name = "ink";
                nixos.marks = [ "ink" ];
                sub = A.guard (A.pred.all [
                  (A.pred.has "loom")
                  (A.pred.has "bobbin")
                ]) (T.term.ref (child i));
              };
            in
            {
              right = {
                output.includes = [
                  (ink 0)
                  (ink 1)
                ];
                scope = b.listToAttrs (
                  map
                    (i: {
                      name = child i;
                      value = { bobbin, ... }: { description = bobbin; };
                    })
                    [
                      0
                      1
                    ]
                );
              };
            };
      };
      cnf = {
        nodeKinds = [
          "loom"
          "bobbin"
        ];
        keySemantics.nixos.category = "class";
        inherit (d) ref;
      };
      tree =
        (M.evalModuleTree { } [
          { options.aspects = (A.mkAspectSchema cnf).mkAspectOption { }; }
          { aspects = d.nodes; }
        ]).config.aspects;
      names =
        if both then
          [
            "red"
            "blue"
          ]
        else
          [ "red" ];
      rel =
        A.instancesFor cnf tree
          {
            containment = { };
            cuts = { };
            suppliers = {
              ${id "h"}.loom = "h";
              ${id "a"}.bobbin = "a";
              ${id "b"}.bobbin = "b";
            };
          }
          (
            lib.genAttrs names (x: {
              members = [ "g" ];
              sources = {
                loom = id "h";
                bobbin = id (if x == "red" then "a" else "b");
              };
            })
          );
      iid = b.head rel.reaches.red.g;
      e = b.head rel.vertices.${iid}.entry.includes;
      sites = A.includeSitesOfInstance cnf tree rel iid;
      p = genDelivery.project {
        selectNodes =
          _:
          lib.genAttrs names (_: {
            aspects = [ "g" ];
          });
        instances = rel;
      } cnf { aspects = tree; };
      marks =
        (M.evalModuleTree { } (
          [
            {
              options.marks = M.mkOption {
                type = M.listOf M.raw;
                default = [ ];
              };
            }
          ]
          ++ p.nodes.red.classes.nixos
        )).config.marks;
    in
    {
      inherit marks;
      positioned = b.unsafeGetAttrPos "name" e != null;
      field = (b.tryEval e.sub.description).value;
      targets = map (x: x.target or null) sites;
      digest = map (x: x.info.digest or null) sites;
    };
  one = read false;
  two = read true;
in
{
  construct = [ "a-refused-field-separates-named-copies" ];
  check = asserts (
    one.positioned
    && two.positioned
    && one.field == "a"
    && two.field == false
    && b.length (lib.unique one.targets) == 1
    && b.length (lib.unique two.targets) == 2
    && b.all (x: x != null) one.digest
    &&
      two.digest == [
        null
        null
      ]
    && one.marks == [ "ink" ]
    &&
      two.marks == [
        "ink"
        "ink"
      ]
  );
}
