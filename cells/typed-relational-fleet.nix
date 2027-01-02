{
  asserts,
  fleetSolved,
  fleetWithheld,
  fleetUnregistered,
  h0Id,
  d0Id,
}:
let
  gExact = fleetSolved.aggregate.groups.exact_violated;
  gUndec = fleetSolved.aggregate.groups.undecided;
  gWithheld = fleetWithheld.aggregate.groups.exact_violated;
in
{
  construct = [ "typed-relational-fleet" ];
  check = asserts (
    (fleetSolved.model.resolve (
      fleetSolved.atom "usesDb" [
        h0Id
        d0Id
      ]
    )).included
    && gExact.status == "exact"
    && gExact.sum == 7
    && gExact.decision == "true"
    && gUndec.status == "undefined"
    && gUndec.decision == "undefined"
    && gWithheld.decision == "withheld"
    && !(builtins.tryEval (fleetWithheld.aggregate.facts "g")).success
    && !(builtins.tryEval (builtins.deepSeq fleetUnregistered fleetUnregistered)).success
  );
}
