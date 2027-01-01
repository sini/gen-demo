# A rule's header may be written or published, `{ __functor; __functionArgs; }`, as `setFunctionArgs` and every wrapper
# that keeps a header makes it. Red at a gen-rules that carries the published one unlowered: gen-program is then
# handed a function where it expects a clause, and refuses the whole program.
#
# At two places stand two givers of `dye` and two rules that are one function. Written and published, the rules are the
# same firings. Where the published header leaves `dye` out, the rule is never handed it and says its default.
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
    attrValues
    concatMap
    functionArgs
    hashString
    sort
    ;
  cnf = {
    nodeKinds = null;
    moduleArgs = { };
  };
  publish = header: f: {
    __functor = _: f;
    __functionArgs = header;
  };
  kept = f: publish (functionArgs f) f;
  say = shade: {
    ctor = "deliver";
    payload = { inherit shade; };
  };
  give = dye: {
    ctor = "member";
    kind = "bath";
    payload = { inherit dye; };
  };
  load =
    rules:
    (genMerge.evalModuleTree { } [
      {
        options.lambdas = genRules.lambdas;
        options.rules = genMerge.mkOption {
          type = genMerge.lazyAttrsOf genMerge.raw;
        };
      }
      (genRules.defunctionalize {
        inherit cnf;
        key = "gen-demo:a-rules-published-header";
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
      } { inherit rules; })
    ]).config;
  names = prior: {
    inherit prior;
    supplies = [ "bath" ];
    fact = v: {
      head = "${v.ctor}:${v.firing}";
      relata = [ ];
    };
    abnormal =
      { policy, at }:
      {
        head = "ab:${policy}@${at}";
        relata = [ ];
      };
  };
  # the firings at both places once nobody gives anything new, and what each says
  solve =
    readers:
    let
      rules = {
        madder = { thimble, ... }: [ (give "red") ];
        woad = { thimble, ... }: [ (give "blue") ];
      }
      // readers;
      loom = load rules;
      door = genRules.mkApply {
        inherit cnf;
        inherit (loom) lambdas;
      };
      go =
        r:
        if r ? message || r.settled or false then r else go (genProgram.instanceDeclarations (names r) [ ]);
      r = go (
        genProgram.instanceDeclarations (names null) (
          concatMap
            (
              at:
              map (name: {
                body = genProgram.admit {
                  inherit name;
                  declared = [
                    "dye"
                    "thimble"
                  ];
                  clauses = [ loom.rules.${name} ];
                };
                context.thimble = at;
                sources.thimble = "thimble:${hashString "sha256" at}";
                when = t.always;
                inherit at door;
                # `unread` stands in the same table and nobody asks it
              }) (builtins.filter (n: n != "unread") (attrNames rules))
            )
            [
              "cellar"
              "loft"
            ]
        )
      );
    in
    if r ? message then
      {
        firings = [ ];
        said = [ "refused: ${r.message}" ];
      }
    else
      {
        firings = attrNames r.firings;
        said = sort builtins.lessThan (
          concatMap (f: if f.payload ? shade then [ "${f.at}:${f.payload.shade}" ] else [ ]) (
            attrValues r.firings
          )
        );
      };
  twice =
    f:
    solve {
      skein = f;
      selvage = f;
    };
  bodies = {
    required = { dye, ... }: [ (say dye) ];
    optional =
      {
        dye ? "undyed",
        ...
      }:
      [ (say dye) ];
    closed = { thimble, dye }: [ (say "${thimble}-${dye}") ];
    nothing = { }: [ (say "plain") ];
    inside = { thimble, ... }: [ ({ dye, ... }: [ (say "${thimble}-${dye}") ]) ];
  };
  atBoth = builtins.concatMap (x: [
    "cellar:${x}"
    "loft:${x}"
  ]);
in
{
  construct = [ "a-rules-published-header-is-read-as-a-written-one" ];
  check = asserts (
    builtins.all (f: twice (kept f) == twice f) (attrValues bodies)
    &&
      twice ({ thimble, ... }: [ (kept ({ dye, ... }: [ (say "${thimble}-${dye}") ])) ])
      == twice bodies.inside
    &&
      (solve { skein = kept bodies.required; }).said == sort builtins.lessThan (atBoth [
        "red"
        "blue"
      ])
    # named, the rule is told each dye; left out, never
    && builtins.all (x: builtins.elem x (solve { skein = bodies.optional; }).said) (atBoth [
      "red"
      "blue"
    ])
    && (solve { skein = publish { thimble = false; } bodies.optional; }).said == atBoth [ "undyed" ]
    # a header that throws, or that its lambda cannot be called by, costs the rule it stands on
    &&
      (solve {
        skein = kept bodies.optional;
        unread = publish (throw "nobody asked") bodies.required;
      }).said == (solve { skein = bodies.optional; }).said
    && !(builtins.tryEval (solve { skein = publish { } bodies.required; }).said).success
  );
}
