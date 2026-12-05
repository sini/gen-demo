# `escape-retired-closure-crosses-the-door` — C159, den-hoag-lwbb1 unit 3 U3r. gen-program publishes
# no escape (den-hoag-ufv7b); the escape-era record handed to `admit` is not the normal form and is
# refused `policy-body/skeleton-malformed`; the same closure, lowered at a rule position, fires
# through the gen-rules door within its contract.
{
  asserts,
  c159EscapePublished,
  c159Admitted,
  c159DoorFired,
}:
let
  refusedAs = code: r: (r.refused or false) && r.code == code;
in
{
  construct = [ "escape-is-retired-a-closure-crosses-the-door" ];
  check = asserts (
    !c159EscapePublished
    && refusedAs "policy-body/skeleton-malformed" c159Admitted
    &&
      map (d: builtins.removeAttrs d [ "__mint" ]) c159DoorFired == [
        {
          ctor = "member";
          kind = "selvage";
          payload.weft = "brass";
        }
      ]
  );
}
