{
  asserts,
  c25Inspect,
  c25Payload,
  c25Relations,
  pipingDeclarations,
  pipingHead,
  mdl,
  seamPromotion,
}:
let
  i = c25Inspect.mkInspector {
    register = {
      thimble = c25Payload.thimbles;
      bobbin = c25Payload.bobbins;
    };
    relations = c25Relations // {
      piping.grosgrain = [ "faille" ];
    };
    declarations = pipingDeclarations;
    model = mdl;
    minted = seamPromotion;
  };
  why = i.why (
    builtins.toJSON [
      "piping"
      "grosgrain"
      "faille"
    ]
  );
  pair = {
    src = "grosgrain";
    dst = "faille";
  };
in
{
  construct = [ "graph-interrogated" ];
  check = asserts (
    why.declarations == [ { site = "relations.piping.grosgrain"; } ]
    && map (d: d.rule.head) why.derivations == [ pipingHead ]
    &&
      i.query "SELECT src, dst FROM edge WHERE hasRule = TRUE AND hasDeclaration = TRUE" == [
        (
          pair
          // {
            witness = [
              [
                {
                  edge = "piping";
                  from = "grosgrain";
                  to = "faille";
                }
              ]
            ];
          }
        )
      ]
    && i.show "SELECT src, dst FROM edge WHERE label = 'piping' AND hasRule = FALSE" == [ ]
  );
}
