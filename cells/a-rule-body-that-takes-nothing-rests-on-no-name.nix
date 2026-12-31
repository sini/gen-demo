# A rule body written `{ ... }:` binds nothing, so what it says rests on no name of its place. When the place gains
# a name, the body says the same thing once more, and it is the same firing: the first pass's answer is carried
# into the second. A body that holds its whole context, `args:`, may have read the name, and is refused there.
{
  asserts,
  genAlgebra,
  genMerge,
  genProgram,
  genRules,
  inputs,
}:
let
  t = (genAlgebra.term inputs.gen.lib.substrate.identity.hashIdentity).term;
  inherit (builtins)
    attrNames
    concatMap
    hashString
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
  bodies = {
    plain = { ... }: [ (said "plain") ];
    # a rule inside it takes the thimble, and is each place's own
    around = { ... }: [ ({ thimble, ... }: [ (said "around-${thimble}") ]) ];
    inside = { thimble, ... }: [ ({ ... }: [ (said "inside-${thimble}") ]) ];
    empty = { }: [ ({ thimble, ... }: [ (said "empty-${thimble}") ]) ];
    whole = args: [ (said "whole") ];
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
        key = "gen-demo:a-rule-body-that-takes-nothing";
        lambdasPath = [ "lambdas" ];
        rulePaths = [
          {
            path = [ "rules" ];
            contract = {
              emits = [ "delivery" ];
              binds = null;
              suppresses = null;
            };
          }
        ];
      } { rules = bodies; })
    ]).config;
  door = genRules.mkApply {
    inherit cnf;
    inherit (loom) lambdas;
  };
  atom = head: {
    inherit head;
    relata = [ ];
  };
  # two places, each with a thimble of its own, and `more` beside it at both
  fire =
    name: more:
    genProgram.instanceDeclarations
      {
        fact = v: atom "${v.payload.shade}@${v.at}";
        abnormal = { policy, at }: atom "ab:${policy}@${at}";
        suppliedFact = { name, at }: atom "supplied:${name}@${at}";
      }
      (
        map
          (
            at:
            let
              context = {
                thimble = at;
              }
              // more;
            in
            {
              body = genProgram.admit {
                inherit name;
                declared = [
                  "dye"
                  "thimble"
                ];
                clauses = [ loom.rules.${name} ];
              };
              inherit at context door;
              when = t.always;
              sources = mapAttrs (n: _: "${n}:${hashString "sha256" "${n}@${at}"}") context;
            }
          )
          [
            "cellar"
            "loft"
          ]
      );
  solve =
    prior: complete: declarations:
    genProgram.model {
      program = genProgram.program [ ] declarations;
      interpretation = [ ];
      inherit complete prior;
    };
  carried =
    name:
    let
      one = fire name { };
      two = fire name { dye = "indigo"; };
      told =
        (solve (solve null false one.declarations) true (one.declarations ++ two.declarations)).trueAtoms;
      answer = {
        told = builtins.sort builtins.lessThan (
          concatMap (a: if builtins.match "supplied:.*" a == null then [ a ] else [ ]) told
        );
        sameFirings = attrNames one.firings == attrNames two.firings;
        firings = builtins.length (attrNames two.firings);
      };
      read = builtins.tryEval (builtins.deepSeq answer answer);
    in
    if read.success then read.value else "refused";
  onceAtEach = told: {
    inherit told;
    sameFirings = true;
    firings = 2;
  };
in
{
  construct = [ "a-rule-body-that-takes-nothing-rests-on-no-name" ];
  check = asserts (
    carried "plain" == onceAtEach [
      "plain@cellar"
      "plain@loft"
    ]
    &&
      carried "around" == onceAtEach [
        "around-cellar@cellar"
        "around-loft@loft"
      ]
    &&
      carried "inside" == onceAtEach [
        "inside-cellar@cellar"
        "inside-loft@loft"
      ]
    &&
      carried "empty" == onceAtEach [
        "empty-cellar@cellar"
        "empty-loft@loft"
      ]
    && carried "whole" == "refused"
  );
}
