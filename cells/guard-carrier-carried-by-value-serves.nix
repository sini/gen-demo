# `a-guard-carrier-carried-by-value` — guard-carrier-carried-by-value-serves, den-hoag-dmdou. `coat`
# includes the guard carrier `pocket` by value: both closures are registered, and `coat` serves what
# `pocket` serves where it stands. Red if a carrier value reaches the guard-record arm again: `coat`
# aborts uncatchably, `attribute 'condition' missing`. A carrier's term identity is the one mint
# (den-hoag-47cn): `tippet` keys `guard-carrier:…`, and `pocket`, holding a module function's applied
# element, refuses catchably. Red if a carrier keys outside the mint again (`guard:carrier:…`), or if a
# sealed carrier keys by source position (`guard-loc:pocket`).

{
  asserts,
  carriedByValueRegistrations,
  carriedByValueCoat,
  carriedByValuePocket,
  carriedByValueTippetKey,
  carriedByValuePocketKeyRefused,
}:

{
  construct = [ "a-guard-carrier-carried-by-value" ];
  check = asserts (
    carriedByValueRegistrations == 2
    &&
      carriedByValueCoat == [
        "tuck-pewter"
        "hem-pewter"
      ]
    && carriedByValueCoat == carriedByValuePocket
    && builtins.substring 0 14 carriedByValueTippetKey == "guard-carrier:"
    && carriedByValuePocketKeyRefused
  );
}
