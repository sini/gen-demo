# Both hosts can use a local spelling if the key also names its parent.
{ asserts, spawnClaims }:
{
  construct = [ "a-spawned-id-has-one-owner" ];
  check = asserts (
    spawnClaims.single == "db"
    &&
      spawnClaims.byHost == [
        "db"
        "web"
      ]
    && !(builtins.tryEval spawnClaims.ambiguous).success
  );
}
