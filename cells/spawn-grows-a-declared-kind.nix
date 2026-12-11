# `spawn-grows-a-declared-kind` — C112, den-hoag-39b95. gen-scope's `spawns` grows a node set by
# one rank of the declared kind order: a `selvage` host's `picot` spawn reads the host's own
# declarations through the spawn handle (`self.node`, never an evaluated attribute) and returns
# children keyed by identity with no `id`, `kind` or `parent` — the substrate stamps all three, the
# `id` from the key — and gen-scope's query `containedAs` answers each child's edge label, the entry's
# `picot`. Each child is then an ordinary node whose attributes evaluate.
#
# Red before gen-scope stamped the `id`: an id-less child aborted `attribute 'id' missing`, uncatchably.
# Live control: a host declaring no picots spawns none, so the set grows off the declaration.
{ asserts, genScope }:
{
  construct = [ "spawn-grows-the-rank-below-keyed-by-identity" ];
  check = asserts (
    let
      kinds = genScope.mkKinds [
        (genScope.mkKind { } "picot")
        (genScope.mkKind {
          below = [ "picot" ];
          spawns.picot.produced = "picot";
          spawns.picot.builder =
            self: id:
            builtins.listToAttrs (
              map (p: {
                name = "picot:${p}@${id}";
                value.decls.shade = "${p}-${(self.node id).decls.dye}";
              }) ((self.node id).decls.picots or [ ])
            );
        } "selvage")
      ];
      ev =
        genScope.eval { }
          {
            children = _: _: { };
            shade = self: id: (self.node id).decls.shade or null;
          }
          (
            genScope.mkRoots {
              inherit kinds;
              parentGraph = genScope.graph.overlay (genScope.graph.node "lace") (genScope.graph.node "fringe");
              kindById = {
                lace = "selvage";
                fringe = "selvage";
              };
              decls = {
                lace = {
                  dye = "madder";
                  picots = [
                    "tatting"
                    "ruche"
                  ];
                };
                fringe.dye = "woad";
              };
            }
          );
      grown = [
        "picot:ruche@lace"
        "picot:tatting@lace"
      ];
    in
    builtins.sort builtins.lessThan ev.allNodeIds == [
      "fringe"
      "lace"
    ]
    ++ grown
    && builtins.all (
      k:
      let
        n = ev.node k;
      in
      n.id == k && n.kind == "picot" && n.parent == "lace" && genScope.containedAs ev k == "picot"
    ) grown
    && ev.get "picot:tatting@lace" "shade" == "tatting-madder"
  );
}
