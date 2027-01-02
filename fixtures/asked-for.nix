# A hall with the loom `chapel` and its two shuttles, bone and horn; bone holds the bobbin `silk`. `weave` takes aspects
# as their author writes them, in one piece or in several (`pieces`), and reads what a scope has twice: woven, and asked
# of its graph. A mark says whose it is (`tag-bone`), so every answer says who gets what, and a mark that arrives
# twice stands there twice.
{
  genAspects,
  genDelivery,
  genMerge,
  genRules,
  inputs,
  lib,
  ...
}:
let
  id = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  entities = {
    hall = {
      key = "hall";
      parent = null;
    };
    chapel = {
      key = "loom";
      parent = "hall";
    };
    bone = {
      key = "shuttle";
      parent = "chapel";
    };
    horn = {
      key = "shuttle";
      parent = "chapel";
    };
    silk = {
      key = "bobbin";
      parent = "bone";
    };
  };
  sourcesOf =
    n:
    {
      ${entities.${n}.key} = id n;
    }
    // lib.optionalAttrs (entities.${n}.parent != null) (sourcesOf entities.${n}.parent);
  marksOf =
    modules:
    lib.sort lib.lessThan
      (genMerge.evalModuleTree { } (
        [
          {
            options.marks = genMerge.mkOption {
              type = genMerge.types.listOf genMerge.types.str;
              default = [ ];
            };
          }
        ]
        ++ modules
      )).config.marks;
  words = lib.concatStringsSep " ";
in
{
  piece = n: { weave.marks = [ n ]; };
  names = xs: { includes = xs; };
  weave =
    {
      pieces,
      members ? [ "pattern" ],
      at ? "chapel",
      # whether the set of names is declared; where it is not, a name that nobody supplies decides nothing
      closed ? true,
    }:
    let
      declared = if closed then lib.unique (lib.mapAttrsToList (_: e: e.key) entities) else null;
      base = {
        nodeKinds = declared;
        keySemantics = {
          weave.category = "class";
          omit.category = "cut";
        };
        moduleArgs = {
          config = true;
          lib = true;
        };
        aspectModules = [ (genRules.lambdasMount "lambdas") ];
      };
      values =
        (genMerge.evalModuleTree { } (
          [
            {
              options.aspects = (genAspects.mkAspectSchema base).mkAspectOption { };
              options.lambdas = genRules.lambdas;
            }
          ]
          ++ lib.imap0 (
            i: aspects:
            genRules.defunctionalize {
              cnf = base;
              inherit declared;
              key = "gen-demo:asked-for:${toString i}";
              lambdasPath = [ "lambdas" ];
              aspectPaths = [ [ "aspects" ] ];
            } { inherit aspects; }
          ) pieces
        )).config;
      cnf = base // {
        ref = genRules.mkApply {
          cnf = base;
          inherit declared;
          inherit (values) lambdas;
        };
      };
      projected = genDelivery.project {
        selectNodes = _: { ${at}.aspects = members; };
        instances =
          genAspects.instancesFor cnf values.aspects
            {
              suppliers = lib.mapAttrs' (n: e: lib.nameValuePair (id n) { ${e.key} = n; }) entities;
              containment = builtins.mapAttrs (n: e: {
                inherit (e) parent key;
                identity = id n;
                marked = false;
                bindings = { };
              }) entities;
              cuts = { };
            }
            {
              ${at} = {
                inherit members;
                sources = sourcesOf at;
              };
            };
      } cnf values;
      graph = projected.membershipGraph.${at};
      markOf =
        key: words (marksOf (lib.filter (v: v != null) [ ((graph.itemAt key).entry.weave or null) ]));
      try =
        x:
        let
          r = builtins.tryEval (builtins.deepSeq x x);
        in
        if r.success then r.value else "refused";
      woven = try (words (marksOf (projected.nodes.${at}.classes.weave or [ ])));
      asked = try (
        words (
          lib.sort lib.lessThan (lib.filter (n: n != "") (map markOf (builtins.attrNames graph.items)))
        )
      );
      # Whether what bears the mark `from` leads to what bears `to`, over any number of steps of `stepsOf`.
      leads =
        stepsOf: from: to:
        let
          below =
            keys:
            map (x: x.key) (
              builtins.genericClosure {
                startSet = map (key: { inherit key; }) keys;
                operator = x: map (key: { inherit key; }) (stepsOf x.key).successors;
              }
            );
          bears = mark: key: markOf (stepsOf key).item == mark;
        in
        builtins.any (key: bears from key && builtins.any (bears to) (below (stepsOf key).successors)) (
          below graph.roots
        );
    in
    {
      # what the scope has, where the two readings agree
      has = if woven == "refused" || woven == asked then woven else { inherit woven asked; };
      # what an engine builds the scope from
      modules = projected.nodes.${at}.classes.weave or [ ];
      # for one who asked, and for all who did
      leadsFor = leads graph.occurrenceAt;
      leadsForAny = leads (item: {
        inherit item;
        inherit (graph.itemAt item) successors;
      });
    };
}
