# Red at a gen-dispatch that accepts the shared identity: both rules are then suppressed in silence.
{ asserts, osiRead }:
{
  construct = [ "override-refuses-a-replacement-with-the-same-identity" ];
  check = asserts (
    osiRead == {
      sameIdentityRefused = true;
      ownIdentityFires = [ "right" ];
    }
  );
}
