# `a-subtree-route-crosses-a-boundary-by-what-the-route-is` — G5, G5′ and G6. A subtree route over a projection `project` built without `instances` is refused
# (its default containment is `null`; an empty forest would read it open); so are `from` carrying both
# `node` and `subtree`, neither, or a root that is no projection node; so is a root or target the relation
# was handed no scope for (its entities are unknown); and `forward` itself takes no `containment` (one
# hand-off). Red if any of them delivers (gen-delivery main reads the both-keys shape as its `node`; a
# scope-less node read as binding no entity opens the route).
{ asserts, subtreeAdmission }:
{
  construct = [ "a-subtree-route-crosses-a-boundary-by-what-the-route-is" ];
  check = asserts (
    subtreeAdmission.g5
    && subtreeAdmission.g5p.both
    && subtreeAdmission.g5p.neither
    && subtreeAdmission.g5p.notANode
    && subtreeAdmission.g5p.scopelessTarget
    && subtreeAdmission.g5p.scopelessRoot
    && subtreeAdmission.g6
  );
}
