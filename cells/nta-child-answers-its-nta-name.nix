# `nta-child-answers-its-nta-name` — den-hoag-f77c8 U1a. gen-scope's query `containedAs` answers an
# `nta` child the name of the NTA that produced it, read from the host's product by membership: a
# `skein` host declares two NTAs, `ply` and `braid`, and each child answers its own family's name,
# while its record carries no published `containedAs` field. The unlabelled root answers null.
#
# Red before the query: gen-scope published no `containedAs`, so no `nta` child's edge label could
# be read at all. Live control: an identifier spelled under `ply` that the product does not carry is
# refused, as `node` refuses it, rather than answered the name its spelling names.
{ asserts, genScope }:
{
  construct = [ "nta-child-answers-its-nta-name" ];
  check = asserts (
    let
      seedAt = k: [
        {
          attr = "defs";
          def = 0;
          at = [ k ];
        }
      ];
      ev =
        genScope.eval { }
          {
            children = _: _: { };
            defs =
              self: id:
              let
                n = (self.node id).decls;
              in
              if n ? seed then map (e: e.value) n.seed else n.defs;
          }
          {
            nodes.hank = {
              id = "hank";
              kind = "skein";
              parent = null;
              decls.defs = [
                {
                  warp = { };
                  weft = { };
                }
              ];
            };
            nodeOrder = [ "hank" ];
            kinds = genScope.mkKinds [
              (genScope.mkKind {
                nta.ply = _: id: if id == "hank" then { strand.warp = seedAt "warp"; } else { };
                nta.braid = _: id: if id == "hank" then { plait.weft = seedAt "weft"; } else { };
              } "skein")
            ];
          };
      idOf =
        name: group: key:
        genScope.mintNtaId {
          host = "hank";
          inherit name group key;
        };
      refused = v: !(builtins.tryEval (builtins.deepSeq v v)).success;
    in
    genScope.containedAs ev (idOf "ply" "strand" "warp") == "ply"
    && genScope.containedAs ev (idOf "braid" "plait" "weft") == "braid"
    && genScope.containedAs ev "hank" == null
    && !((ev.node (idOf "ply" "strand" "warp")) ? containedAs)
    && refused (genScope.containedAs ev (idOf "ply" "strand" "absent"))
  );
}
