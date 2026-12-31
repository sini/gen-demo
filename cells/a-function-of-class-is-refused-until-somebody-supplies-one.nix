# `a-function-of-class-is-refused-until-somebody-supplies-one`: `class` is a name of gen-aspects' own, which no
# framework declares. The pattern `trim` is a function of it, and a thimble that lists `trim` receives stitches.
#
#   D1 nobody supplies a class: the thimble refuses, however `trim` is written (in a function of the thimble,
#      in inline content, beside plain stitches, by name, on its own). Red where the stitches of `trim` are
#      lost without a word.
#   D2 the thimble beside it, which does not list `trim`, is served.
#   D3 what to write instead: supply a class, give it a default, or write the function at the class key,
#      where the class's own module system hands it the argument (the framework lists it in `moduleArgs`).
#   D4 another loom has a class and this thimble has none: `trim` is for that loom, and gives nothing here.
#   D5 `chalk` is the framework's own name. Nobody supplies one, so a function of it gives nothing.
#   D6 whether anybody has a class is asked for a function that lacks one, and for nothing else. Beside a
#      supplier that cannot be read, a question about the name and a function that has one are served, in
#      what the thimble receives and in the steps of its membership graph.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
  genRules,
  inputs,
}:
let
  entity = n: inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: n);
  t = genMerge.types;
  stitch = s: { couching.stitches = [ s ]; };
  # `handed`: whether the module system of the class hands its modules a `class`
  cnfOf = handed: {
    nodeKinds = {
      loom = true;
      thimble = true;
      chalk = false;
    };
    keySemantics.couching.category = "class";
    moduleArgs = {
      config = true;
    }
    // (if handed then { class = true; } else { });
    aspectModules = [ (genRules.lambdasMount "lambdas") ];
  };
  thimble = n: {
    parent = "faille";
    key = "thimble";
    identity = entity n;
    marked = false;
    bindings = { };
  };
  # `pewter` lists `hem`, and `damask` beside it lists `plain` alone. `held`: who has a class.
  projectedOf =
    {
      defs,
      held ? { },
      handed ? false,
      others ? { },
    }:
    let
      cnf0 = cnfOf handed;
      declared = builtins.attrNames cnf0.nodeKinds;
      values =
        (genMerge.evalModuleTree { } [
          ((genAspects.mkAspectSchema cnf0).mkAspectModule { })
          { options.lambdas = genRules.lambdas; }
          (genRules.defunctionalize
            {
              cnf = cnf0;
              inherit declared;
              key = "patterns";
              lambdasPath = [ "lambdas" ];
              aspectPaths = [
                {
                  path = [ "aspects" ];
                  retainsLifts = true;
                }
              ];
            }
            {
              config.aspects = {
                plain = stitch "plain";
              }
              // defs;
            }
          )
        ]).config;
      cnf = cnf0 // {
        ref = genRules.mkApply {
          inherit (values) lambdas;
          cnf = cnf0;
          inherit declared;
        };
      };
      members = {
        pewter = [ "hem" ];
        damask = [ "plain" ];
      };
    in
    genDelivery.project {
      selectNodes = _: builtins.mapAttrs (_: aspects: { inherit aspects; }) members;
      instances =
        genAspects.instancesFor cnf values.aspects
          {
            suppliers = {
              ${entity "faille"}.loom = "faille";
              ${entity "pewter"}.thimble = "pewter";
              ${entity "damask"}.thimble = "damask";
            }
            // builtins.listToAttrs (
              map (c: {
                name = entity c;
                value.class = c;
              }) (builtins.attrValues held)
            )
            // others;
            containment = {
              faille = {
                parent = null;
                key = "loom";
                identity = entity "faille";
                marked = false;
                bindings = { };
              };
              pewter = thimble "pewter";
              damask = thimble "damask";
            };
            cuts = { };
          }
          (
            builtins.mapAttrs (n: members: {
              inherit members;
              sources = {
                loom = entity "faille";
                thimble = entity n;
              }
              // (if held ? ${n} then { class = entity held.${n}; } else { });
            }) members
          );
    } cnf values;
  # The steps of `pewter`'s membership graph can be read.
  walks =
    args:
    let
      g = (projectedOf args).membershipGraph.pewter;
    in
    (builtins.tryEval (builtins.deepSeq (map (k: (g.itemAt k).successors) g.roots) true)).success;
  # What the two receive.
  stitches =
    args:
    let
      handed = args.handed or false;
    in
    builtins.mapAttrs (
      _: node:
      let
        r = builtins.tryEval (
          builtins.sort builtins.lessThan
            (genMerge.evalModuleTree { specialArgs = if handed then { class = "couching"; } else { }; } (
              [
                {
                  options.stitches = genMerge.mkOption {
                    type = t.listOf t.str;
                    default = [ ];
                  };
                }
              ]
              ++ node.classes.couching or [ ]
            )).config.stitches
        );
      in
      if r.success then r.value else "refused"
    ) (projectedOf args).nodes;

  trim = { class, ... }: stitch "trim-${class}";
  spellings = part: {
    inFunction.hem.includes = [ ({ thimble, ... }: { includes = [ part ]; }) ];
    inContent.hem.includes = [
      ({ thimble, ... }: { includes = [ (stitch "edge" // { includes = [ part ]; }) ]; })
    ];
    besideStitches.hem.includes = [ ({ thimble, ... }: stitch "edge" // { includes = [ part ]; }) ];
    byName = {
      hem.includes = [ ({ thimble, ... }: { includes = [ "trim" ]; }) ];
      trim = part;
    };
    onItsOwn.hem = part;
  };
  everySpelling =
    part: held: builtins.mapAttrs (_: defs: stitches { inherit defs held; }) (spellings part);
  # What each spelling gives beside the part, and with the part's stitch `s`.
  without = {
    inFunction = [ ];
    inContent = [ "edge" ];
    besideStitches = [ "edge" ];
    byName = [ ];
    onItsOwn = [ ];
  };
  receives = f: builtins.mapAttrs (_: beside: f beside) without;
  pewter = builtins.mapAttrs (_: r: r.pewter);

  refused = everySpelling trim { };
  d1 = pewter refused == receives (_: "refused");
  d2 = builtins.all (r: r.damask == [ "plain" ]) (builtins.attrValues refused);
  d3 =
    pewter (everySpelling trim { pewter = "lace"; }) == receives (beside: beside ++ [ "trim-lace" ])
    &&
      pewter (
        everySpelling (
          {
            class ? "none",
            ...
          }:
          stitch "trim-${class}"
        ) { }
      ) == receives (beside: beside ++ [ "trim-none" ])
    &&
      (stitches {
        handed = true;
        defs.hem.includes = [
          (
            { thimble, ... }:
            {
              couching = { class, ... }: { stitches = [ "trim-${class}" ]; };
            }
          )
        ];
      }).pewter == [ "trim-couching" ];
  d4 = pewter (everySpelling trim { elsewhere = "lace"; }) == without;
  d5 = pewter (everySpelling ({ chalk, ... }: stitch "chalk") { }) == without;
  beside = args: args // { others.unread = throw "a supplier nobody asked for"; };
  question = beside {
    defs.hem = genAspects.guard (genAspects.pred.not (genAspects.pred.has "class")) (stitch "edge");
  };
  having = beside {
    defs.hem = trim;
    held.pewter = "lace";
  };
  lacking = beside { defs.hem = trim; };
  d6 =
    (stitches question).pewter == [ "edge" ]
    && walks question
    && (stitches having).pewter == [ "trim-lace" ]
    && walks having
    && (stitches lacking).pewter == "refused"
    && !(walks lacking);
in
{
  construct = [ "a-function-of-class-is-refused-until-somebody-supplies-one" ];
  inherit
    d1
    d2
    d3
    d4
    d5
    d6
    ;
  check = asserts (d1 && d2 && d3 && d4 && d5 && d6);
}
