# `a-refined-facet-judges-the-offered-value`: the hole admits a count of 8 or more, written plainly or as a
# default. It refuses a smaller count, also under `mkForce`, the text "12", a bare count and a provider that
# offers none. A `link` that hands the condition the whole provider aspect, or skips the base type, admits
# some of those or refuses the good ones.
{
  asserts,
  genMerge,
  threadedBy,
}:
let
  offered = value: { threadCount = { inherit value; }; };
  admits = spindle: (builtins.tryEval (builtins.length (threadedBy spindle).manifest)).success;
in
{
  construct = [ "a-refined-facet-judges-the-offered-value" ];
  check = asserts (
    map (row: { inherit (row) from to via; }) (threadedBy (offered 12)).manifest == [
      {
        from = "loom/shuttle";
        to = "mill/spindle";
        via = "threadCount";
      }
    ]
    && admits (offered (genMerge.mkDefault 8))
    && builtins.all (spindle: !(admits spindle)) [
      (offered 7)
      (offered (genMerge.mkForce 7))
      (offered "12")
      { threadCount = 12; }
      { }
    ]
  );
}
