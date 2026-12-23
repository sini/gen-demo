# `a-composed-mixin-is-its-members-in-turn`. Red at gen-schema b26ae40: the composition laid the base
# over itself, so `tags` held `base` more than once, the Beta member's `cipher` beat the base's own,
# and the mixin limited to `service` was served on `user`. A composition handing every member the
# original record has no `metricsPort` to build `metricsUrl` from, and reds it too.
{ asserts, cmtRead }:
let
  inTurn = {
    tags = [
      "metrics"
      "base"
    ];
    metricsUrl = "http://localhost:9080";
    cipher = "own";
  };
in
{
  construct = [ "a-composed-mixin-is-its-members-in-turn" ];
  check = asserts (
    cmtRead == {
      listed = inTurn;
      composed = inTurn;
      limited = {
        service = true;
        user = false;
        userAlone = false;
      };
    }
  );
}
