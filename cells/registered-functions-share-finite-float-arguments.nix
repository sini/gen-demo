{
  asserts,
  genProgram,
  genAlgebra,
  genScope,
  inputs,
}:
let
  inherit (inputs.gen.lib.substrate.identity) hashIdentity;
  terms = genAlgebra.term hashIdentity;
  t = terms.term;
  show = genAlgebra.mkIntensional hashIdentity {
    revision = "1";
    members.show = args: _: args.value;
  } "show";
  offer = name: value: {
    at = "here";
    when = t.always;
    context.desk = "here";
    sources.desk = hashIdentity "desk" [ "name" ] (_: "here");
    body = genProgram.body {
      inherit name;
      declared = null;
      clauses = [
        {
          when = t.has "desk";
          body =
            t.ref
              (terms.refId {
                declared = {
                  site = name;
                  reads = [ "desk" ];
                };
              }).right;
          emits = [ "example" ];
          binds = null;
          suppresses = null;
        }
      ];
    };
    door = _: {
      right = {
        scope = { };
        output = [
          {
            ctor = "member";
            kind = "example";
            payload.x = show { inherit value; };
          }
        ];
      };
    };
  };
  count =
    a: b:
    let
      call =
        prior:
        genProgram.instanceDeclarations {
          inherit prior;
          supplies = [ "example" ];
          fact = v: {
            head = "given:${v.firing}";
            relata = [ ];
          };
          abnormal = { policy, at }: {
            head = "ab:${policy}@${at}";
            relata = [ ];
          };
        };
      settled =
        (genScope.ascend {
          members = [ "r" ];
          bottomOf =
            _:
            call null [
              (offer "a" a)
              (offer "b" b)
            ];
          advance = v: { r = call v.r [ ]; };
          settledBy =
            _: _: r:
            r.settled;
          bound = builtins.genList (i: i) 16;
        }).values.r;
    in
    builtins.length settled.supplied.here.x;
in
{
  construct = [ "registered-functions-share-finite-float-arguments" ];
  check = asserts (count 1.5 1.5 == 1 && count 1 1.0 == 2 && count 0.0 (0.0 * (-1.0)) == 2);
}
