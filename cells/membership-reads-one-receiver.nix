{
  asserts,
  genAspects,
  genMerge,
  genDelivery,
  genRules,
  inputs,
}:
let
  cnf = import ../aspect-cnf.nix // {
    nodeKinds = [ "loom" ];
  };
  source = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  aspects =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
      {
        aspects.north.includes = [ "finish" ];
        aspects.finish = genAspects.guard (genAspects.pred.has "loom") { description = "woven"; };
        aspects.south.includes = throw "the south list is broken";
      }
    ]).config.aspects;
  scopes =
    builtins.mapAttrs
      (n: _: {
        members = [ n ];
        sources.loom = source n;
      })
      {
        north = { };
        south = { };
      };
  instances = genAspects.instancesFor cnf aspects {
    suppliers = {
      ${source "north"}.loom = "north";
      ${source "south"}.loom = "south";
    };
    containment = { };
    cuts = { };
  } scopes;
  p = genDelivery.project {
    inherit instances;
    selectNodes = _: builtins.mapAttrs (_: scope: { aspects = scope.members; }) scopes;
  } cnf { inherit aspects; };
  g = p.membershipGraph.north;
  root = g.items.${builtins.head g.roots};
  # South may ask for north's roots even while a nested part in north awaits a supplier.
  openQuestion =
    count: peer:
    let
      declared = [
        "loom"
        "dye"
        "shade"
      ];
      base = {
        keySemantics.nixos.category = "class";
        aspectModules = [ (genRules.lambdasMount "lambdas") ];
      };
      cfg =
        (genMerge.evalModuleTree { } [
          {
            options.aspects = (genAspects.mkAspectSchema base).mkAspectOption { };
            options.lambdas = genRules.lambdas;
          }
          (genRules.defunctionalize
            {
              cnf = base;
              inherit declared;
              key = "weave";
              lambdasPath = [ "lambdas" ];
              aspectPaths = [ [ "aspects" ] ];
            }
            {
              aspects.north.includes = [
                "weave"
                "trim"
              ];
              aspects.weave = { loom, ... }: {
                description = loom;
                includes =
                  let
                    part = { dye, ... }: { description = dye; };
                  in
                  if peer == "nestedFirst" then
                    [
                      { includes = [ part ]; }
                      part
                      "trim"
                    ]
                  else
                    [
                      part
                      "trim"
                    ]
                    ++ (if count == 1 then [ ] else [ part ]);
              };
              aspects.trim.description = "trim";
              aspects.south.includes =
                if peer == "broken" then
                  throw "south"
                else if peer == "fromEdge" then
                  (if knownEdge then [ "trim" ] else [ ])
                else if peer == "fromItem" then
                  (if knownItem then [ "weave" ] else [ ])
                else if peer == "none" then
                  [ ]
                else
                  [ "weave" ];
            }
          )
        ]).config;
      apply = genRules.mkApply {
        cnf = base;
        inherit declared;
        inherit (cfg) lambdas;
      };
      # The peer can settle one or both positions. North alone leaves both open.
      settings = base // {
        ref =
          args:
          let
            result = apply args;
          in
          if count == 1 || !(result ? right.output.includes) || result.right.scope == { } then
            result
          else
            result
            // {
              right = result.right // {
                output = result.right.output // {
                  includes =
                    let
                      wrap =
                        i: x:
                        if builtins.isString x then
                          x
                        else if x ? includes && !(x ? condition) then
                          x // { includes = map (wrap i) x.includes; }
                        else
                          genAspects.guard (genAspects.pred.any [
                            (genAspects.pred.has (if i == 2 && peer == "half" then "shade" else "dye"))
                            (genAspects.pred.has "missing")
                          ]) x.body;
                      xs = result.right.output.includes;
                    in
                    builtins.genList (i: wrap i (builtins.elemAt xs i)) (builtins.length xs);
                };
              };
            };
      };
      here = scopes // {
        south = {
          members = [ "south" ];
          sources.loom = source "north";
          sources.${if count == 1 then null else "dye"} = source "red";
        };
      };
      relation = genAspects.instancesFor settings cfg.aspects {
        suppliers = {
          ${source "north"}.loom = "north";
          ${if count == 1 then null else source "red"}.dye = "red";
        };
        containment = { };
        cuts = { };
      } here;
      result = genDelivery.project {
        instances = relation;
        selectNodes = _: builtins.mapAttrs (_: scope: { aspects = scope.members; }) here;
      } settings cfg;
      graph = result.membershipGraph.north;
      full = result.occurrenceGraph.north;
      first = graph.itemAt (builtins.head graph.roots);
      holder = builtins.head first.successors;
      trim = builtins.elemAt first.successors 1;
      knownItem = (graph.itemAt trim).eid == "trim";
      knownEdge = graph.undecided.items.${holder}.successors == [ trim ];
      keys = builtins.attrNames full.items;
      same =
        k:
        let
          item = graph.itemAt k;
          ref = full.items.${k};
        in
        item.eid == ref.eid && item.oid == ref.oid;
    in
    knownItem
    && builtins.length first.successors == 2
    && (
      if count == 1 then
        knownEdge
      else if peer == "broken" then
        fails (builtins.attrNames graph.items)
      else
        builtins.attrNames graph.items == keys
        && builtins.all same keys
        && graph.undecided == full.undecided
        && graph.itemAt "missing" == null
        &&
          builtins.length keys == (
            if peer == "nestedFirst" then
              5
            else if peer == "half" || peer == "none" then
              3
            else
              4
          )
    );
  fails = value: !(builtins.tryEval (builtins.deepSeq value true)).success;
in
{
  construct = [ "membership-reads-one-receiver" ];
  check = asserts (
    map (key: g.items.${key}.entry.description) root.successors == [ "woven" ]
    && fails p.membershipGraph.south.roots
    && fails instances.reaches
    && openQuestion 1 "broken"
    && openQuestion 1 "fromEdge"
    && openQuestion 2 "broken"
    && openQuestion 2 "fromItem"
    && openQuestion 2 "none"
    && openQuestion 2 "half"
    && openQuestion 2 "both"
    && openQuestion 2 "nestedFirst"
  );
}
