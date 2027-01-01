# Red at a gen-program that applies a body once, in the context the caller hands it: `skein` then says what it
# says without a dye, or a dye whose giver fell. Red too at a gen-rules that says of `{ ... }:` that it reads
# its whole context, and at a view without its condition.
#
# Bodies that are closures, lowered by gen-rules and applied through its door, at two places: `cellar` has the
# body that suppresses, `loft` does not. Then a real build and a real question over the same answers: each
# pair of two names is an aspect of its own, and gen-aspects walks to the ones that hold.
{
  asserts,
  genAlgebra,
  genAspects,
  genMerge,
  genProgram,
  genRules,
  genScope,
  inputs,
}:
let
  inherit (inputs.gen.lib.substrate.identity) hashIdentity;
  t = (genAlgebra.term hashIdentity).term;
  inherit (builtins)
    attrNames
    attrValues
    concatMap
    filter
    genList
    listToAttrs
    mapAttrs
    sort
    ;
  cnf = {
    nodeKinds = null;
    moduleArgs = { };
  };
  give = payload: {
    ctor = "member";
    kind = "bath";
    inherit payload;
  };
  say = shade: {
    ctor = "deliver";
    payload = { inherit shade; };
  };
  weave = target: {
    ctor = "edge";
    inherit target;
  };
  strike = target: {
    ctor = "suppress";
    inherit target;
  };
  sourceOf = kind: name: hashIdentity kind [ "name" ] (_: name);
  atom = head: {
    inherit head;
    relata = [ ];
  };
  names = {
    fact =
      v:
      atom (
        if v.ctor == "member" then
          "bath:${v.firing}"
        else if v.ctor == "edge" then
          "weaves:${v.target}@${v.at}"
        else
          "says:${v.payload.shade}@${v.at}"
      );
    abnormal = { policy, at }: atom "ab:${policy}@${at}";
    supplies = [ "bath" ];
  };

  # The settled result for `closures` at each place of `places`, a list of bodies' names by place.
  settle =
    places: closures:
    let
      loom =
        (genMerge.evalModuleTree { } [
          {
            options.lambdas = genRules.lambdas;
            options.rules = genMerge.mkOption {
              type = genMerge.lazyAttrsOf genMerge.raw;
            };
          }
          (genRules.defunctionalize {
            inherit cnf;
            key = "gen-demo:bodies-give-names-to-each-other";
            lambdasPath = [ "lambdas" ];
            rulePaths = [
              {
                path = [ "rules" ];
                contract = {
                  emits = [
                    "bath"
                    "delivery"
                    "edge"
                  ];
                  binds = null;
                  suppresses = null;
                };
              }
            ];
          } { rules = closures; })
        ]).config;
      door = genRules.mkApply {
        inherit cnf;
        inherit (loom) lambdas;
      };
      applications = concatMap (
        at:
        map (name: {
          body = genProgram.admit {
            inherit name;
            declared = null;
            clauses = [ loom.rules.${name} ];
          };
          context.thimble = "of-${at}";
          inherit at door;
          when = t.always;
          sources.thimble = sourceOf "thimble" at;
        }) places.${at}
      ) (attrNames places);
      call = prior: genProgram.instanceDeclarations (names // { inherit prior; });
    in
    (genScope.ascend {
      members = [ "r" ];
      bottomOf = _: call null applications;
      advance = v: { r = call v.r [ ]; };
      settledBy =
        _: _: r:
        r.settled;
      bound = genList (i: i) 20;
    }).values.r;
  solve =
    r:
    genProgram.model {
      program = genProgram.program [ ] r.declarations;
      interpretation = [ ];
      complete = true;
      prior = null;
    };
  # What `at` says, or weaves: sure, and open.
  told =
    word: m: at:
    let
      of =
        atoms:
        sort (a: b: a < b) (
          concatMap (
            a:
            let
              r = builtins.match "${word}:(.*)@${at}" a;
            in
            if r == null then [ ] else r
          ) atoms
        );
    in
    {
      sure = of m.trueAtoms;
      open = of m.undefinedAtoms;
    };
  sure = shades: {
    sure = shades;
    open = [ ];
  };
  # `drain` is the body that suppresses: in `cellar`, and not in `loft`.
  at2 =
    closures:
    let
      m = solve (
        settle {
          cellar = attrNames closures;
          loft = filter (n: n != "drain") (attrNames closures);
        } closures
      );
    in
    {
      cellar = told "says" m "cellar";
      loft = told "says" m "loft";
    };

  vat = { thimble, ... }: [ (give { dye = "indigo"; }) ];
  skein =
    {
      thimble,
      dye ? "undyed",
      ...
    }:
    [ (say "${dye}-${thimble}") ];
  selvage = { ... }: [ (say "selvage") ];

  # A registered function that two bodies hand round: Gen can see that it is one.
  shiftBy =
    by:
    genAlgebra.mkIntensional hashIdentity {
      revision = "1";
      members.by = a: (n: n + a.by);
    } "by" { inherit by; };
  shift = shiftBy 2;

  # Two names with two values each; `drain` waits for a chain of names and leaves one giver of each.
  pairs = {
    warpA = { thimble, ... }: [ (give { warp = "a"; }) ];
    warpB = { thimble, ... }: [ (give { warp = "b"; }) ];
    weftA = { thimble, ... }: [ (give { weft = "a"; }) ];
    weftB = { thimble, ... }: [ (give { weft = "b"; }) ];
    first = { thimble, ... }: [ (give { count = 1; }) ];
    then_ = { count, ... }: [ (give { tension = count; }) ];
    unread = { thimble, ... }: [ (give { spare = throw "a value that nobody reads was read"; }) ];
    beam =
      { warp, weft, ... }:
      [ (weave "twill-${warp}${weft}") ];
    hem = { thimble, ... }: [ (weave "hem") ];
  };
  # `open`: whether the giver of the first warp stands hangs on its own value.
  drains = {
    decided =
      { tension, ... }:
      [
        (strike "warpA")
        (strike "weftB")
      ];
    open =
      {
        thimble,
        warp ? null,
        tension ? null,
        ...
      }:
      (if warp == "a" then [ (strike "warpA") ] else [ ])
      ++ (if tension == null then [ ] else [ (strike "weftB") ]);
  };
  # The other place gives values that throw when read, and reads none.
  poisoned = { thimble, ... }: [
    (give {
      warp = throw "a value of another place was read";
    })
    (weave "hem")
  ];

  grain = {
    nodeKinds = [ "thimble" ];
    keySemantics.cloth.category = "class";
  };
  # Read at the scope that reaches it, so each is a node of its own there.
  threaded =
    n: includes:
    genAspects.guard (t.has "thimble") {
      cloth.threads = [ n ];
      inherit includes;
    };
  pattern =
    (genMerge.evalModuleTree { } [
      { options.aspects = (genAspects.mkAspectSchema grain).mkAspectOption { }; }
      {
        aspects =
          listToAttrs (
            map
              (n: {
                name = n;
                value = threaded n [ "selvedge" ];
              })
              [
                "twill-aa"
                "twill-ab"
                "twill-ba"
                "twill-bb"
              ]
          )
          // {
            hem = threaded "hem" [ ];
            selvedge = threaded "selvedge" [ ];
          };
      }
    ]).config.aspects;
  # The tree that a scope reaches from `members`, built, and asked.
  walk =
    members:
    let
      rel =
        genAspects.instancesFor (grain // { ref = _: throw "no aspect here is a closure"; }) pattern
          {
            suppliers.${sourceOf "thimble" "cloth"}.thimble = "cloth";
            containment = { };
            cuts = { };
          }
          {
            cloth = {
              inherit members;
              sources.thimble = sourceOf "thimble" "cloth";
            };
          };
    in
    {
      asked = sort (a: b: a < b) (builtins.concatLists (attrValues rel.instantiates));
      built =
        sort (a: b: a < b)
          (genMerge.evalModuleTree { } (
            [
              { options.threads = genMerge.mkOption { type = genMerge.types.listOf genMerge.types.str; }; }
            ]
            ++ map (v: v.entry.cloth) (attrValues rel.vertices)
          )).config.threads;
    };
  # Both readings of one answer: what surely holds, and what may.
  woven =
    drain:
    let
      m = solve (
        settle {
          loft = attrNames pairs ++ [ "drain" ];
          cellar = [ "poisoned" ];
        } (pairs // { inherit drain poisoned; })
      );
      loft = told "weaves" m "loft";
    in
    {
      sure = walk loft.sure;
      possible = walk (sort (a: b: a < b) (loft.sure ++ loft.open));
      cellar = (told "weaves" m "cellar").sure;
    };
  both = threads: {
    asked = threads;
    built = threads;
  };
in
{
  construct = [ "bodies-give-names-to-each-other" ];
  check = asserts (
    # the giver suppressed in one place and not in the other: each place reads its own
    at2 {
      inherit vat skein selvage;
      drain = { thimble, ... }: [ (strike "vat") ];
    } == {
      cellar = sure [
        "selvage"
        "undyed-of-cellar"
      ];
      loft = sure [
        "indigo-of-loft"
        "selvage"
      ];
    }
    # suppressed by a body that takes the name: what hangs on it is open, what does not is there
    &&
      at2 {
        inherit vat skein selvage;
        drain = { dye, ... }: [ (strike "vat") ];
      } == {
        cellar = {
          sure = [ "selvage" ];
          open = [
            "indigo-of-cellar"
            "undyed-of-cellar"
          ];
        };
        loft = sure [
          "indigo-of-loft"
          "selvage"
        ];
      }
    # a function inside `{ ... }:` takes the name
    &&
      at2 {
        inherit vat;
        fringe = { ... }: [ skein ];
        drain = { ... }: [ (strike "vat") ];
      } == {
        cellar = sure [ "undyed-of-cellar" ];
        loft = sure [ "indigo-of-loft" ];
      }
    # a registered function handed round two bodies is one value, and its reader is told once
    &&
      at2 {
        spindle = { ... }: [ (give { yarn = shift; }) ];
        there = { yarn, ... }: [ (give { spun = yarn; }) ];
        back = { spun, ... }: [ (give { yarn = spun; }) ];
        reel = { yarn, ... }: [ (say (toString (yarn 1))) ];
        drain = { ... }: [ (strike "spindle") ];
      } == {
        cellar = sure [ ];
        loft = sure [ "3" ];
      }
    # the same inside a set, which two bodies give and each that hands it on writes anew, function and all: the
    # second giver stands where the first is suppressed, and the circle settles
    &&
      at2 {
        spindle = { ... }: [ (give { yarn.turn = shiftBy 2; }) ];
        whorl = { ... }: [ (give { yarn.turn = shiftBy 2; }) ];
        there = { yarn, ... }: [ (give { spun.turn = shiftBy yarn.turn.args.by; }) ];
        back = { spun, ... }: [ (give { yarn.turn = shiftBy spun.turn.args.by; }) ];
        reel = { yarn, ... }: [ (say (toString (yarn.turn 1))) ];
        drain = { ... }: [ (strike "spindle") ];
      } == {
        cellar = sure [ "3" ];
        loft = sure [ "3" ];
      }
    # two names with two values each: the pair that survives is there once, built and asked alike, and an open
    # one is in the possible reading alone; the other place, whose value throws, answers for itself
    &&
      woven drains.decided == {
        sure = both [
          "hem"
          "selvedge"
          "twill-ba"
        ];
        possible = both [
          "hem"
          "selvedge"
          "twill-ba"
        ];
        cellar = [ "hem" ];
      }
    &&
      woven drains.open == {
        sure = both [
          "hem"
          "selvedge"
          "twill-ba"
        ];
        possible = both [
          "hem"
          "selvedge"
          "twill-aa"
          "twill-ba"
        ];
        cellar = [ "hem" ];
      }
  );
}
