# Red at a gen-program that refuses a closure's declarations for want of an identity, and at one that gives
# them an identity but does not say what the closure lacked: `loft` then says `undyed` beside `indigo`.
#
# In `loft` the closure `vat` gives `dye`. In `cellar` `drain` suppresses `vat`, so the first pass answers
# that nobody gives it, and the caller supplies nothing.
{
  asserts,
  genAlgebra,
  genMerge,
  genProgram,
  genRules,
  inputs,
}:
let
  T = genAlgebra.term inputs.gen.lib.substrate.identity.hashIdentity;
  t = T.term;
  inherit (builtins)
    attrNames
    attrValues
    concatMap
    filter
    hashString
    listToAttrs
    mapAttrs
    ;
  cnf = {
    nodeKinds = null;
    moduleArgs = { };
  };
  said = shade: {
    ctor = "deliver";
    payload = { inherit shade; };
  };
  shadeOf = dye: if dye == null then "undyed" else dye;
  closures = {
    vat =
      { thimble, ... }:
      [
        {
          ctor = "member";
          kind = "bath";
          payload.dye = "indigo";
        }
      ];
    drain =
      { thimble, damp, ... }:
      [
        {
          ctor = "suppress";
          target = "vat";
        }
      ];
    skein =
      {
        thimble,
        dye ? null,
        ...
      }:
      [ (said (shadeOf dye)) ];
    # binds its argument, and is handed the names of its header all the same
    selvage = args@{ thimble, ... }: [ (said "selvage-${shadeOf (args.dye or null)}") ];
    # a closure in the returned list rests on what the outer one lacked
    fringe =
      {
        thimble,
        dye ? null,
        ...
      }:
      [ ({ thimble, ... }: [ (said "fringe-${shadeOf dye}") ]) ];
    # two equal declarations in one list are two firings
    twill = { thimble, ... }: [
      (said "twill")
      (said "twill")
    ];
    whole = args: [ (said "whole-${shadeOf (args.dye or null)}") ];
  };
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
        key = "gen-demo:a-closure-rests-on-what-it-lacked";
        lambdasPath = [ "lambdas" ];
        rulePaths = [
          {
            path = [ "rules" ];
            contract = {
              emits = [
                "bath"
                "delivery"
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
  atom = head: {
    inherit head;
    relata = [ ];
  };
  fire =
    names: contexts:
    genProgram.instanceDeclarations
      {
        fact = v: atom (if v.ctor == "member" then "bath@${v.at}" else "${v.payload.shade}@${v.at}");
        abnormal = { policy, at }: atom "ab:${policy}@${at}";
        suppliedFact = { name, at }: atom "supplied:${name}@${at}";
      }
      (
        concatMap (
          at:
          map (name: {
            body = genProgram.admit {
              inherit name;
              declared = [
                "damp"
                "dye"
                "thimble"
              ];
              clauses = [ loom.rules.${name} ];
            };
            context = contexts.${at};
            inherit at door;
            when = t.always;
            sources = mapAttrs (n: _: "${n}:${hashString "sha256" "${n}@${at}"}") contexts.${at};
          }) names
        ) (attrNames contexts)
      );
  solve =
    prior: complete: declarations:
    genProgram.model {
      program = genProgram.program [ ] declarations;
      interpretation = [ ];
      inherit complete prior;
    };
  first = {
    loft.thimble = "pewter";
    cellar = {
      thimble = "pewter";
      damp = true;
    };
  };
  # Pass one as an answer of its own says which givers stand; what they give joins the contexts of pass two.
  # There `dye` is a fact, and whether `vat` still stands is not asked again. That is safe here because
  # nothing that takes `dye` can strike `vat`: `drain` takes `damp`. Where the striker takes the name, each
  # view of the name is a place of its own, in one pass (gen-program's README, `suppliedFact`).
  twoPasses =
    names:
    let
      one = fire names first;
      stands = solve null true one.declarations;
      given =
        at:
        listToAttrs (
          concatMap (
            f:
            if f.ctor == "member" && f.at == at && (stands.resolve f.head).included then
              map (name: {
                inherit name;
                value = f.payload.${name};
              }) (attrNames f.payload)
            else
              [ ]
          ) (attrValues one.firings)
        );
      two = fire names (mapAttrs (at: context: context // given at) first);
    in
    solve (solve null false one.declarations) true (one.declarations ++ two.declarations);
  toldIn =
    at: m:
    filter (
      a: builtins.match "(ab|supplied):.*" a == null && builtins.match ".*@${at}" a != null
    ) m.trueAtoms;
  headed = [
    "vat"
    "drain"
    "skein"
    "selvage"
    "fringe"
    "twill"
  ];
  settled = twoPasses headed;
  sorted = builtins.sort (a: b: a < b);
in
{
  construct = [ "a-closure-rests-on-what-it-lacked" ];
  check = asserts (
    sorted (toldIn "loft" settled) == [
      "bath@loft"
      "fringe-indigo@loft"
      "indigo@loft"
      "selvage-undyed@loft"
      "twill@loft"
    ]
    &&
      sorted (toldIn "cellar" settled) == [
        "fringe-undyed@cellar"
        "selvage-undyed@cellar"
        "twill@cellar"
        "undyed@cellar"
      ]
    && builtins.length (attrNames (fire [ "twill" ] { inherit (first) loft; }).firings) == 2
    # the closure with its whole context: one pass answers, and its declaration goes no further
    && toldIn "loft" (solve null true (fire [ "whole" ] first).declarations) == [ "whole-undyed@loft" ]
    && !(builtins.tryEval (
      toldIn "loft" (twoPasses [
        "vat"
        "whole"
      ])
    )).success
  );
}
