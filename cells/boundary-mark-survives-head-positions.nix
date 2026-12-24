{ asserts, fourTier }:
let
  run =
    structureMarks:
    fourTier.channel {
      contributions = {
        r = [ ];
        t = [ "T" ];
      };
      inherit structureMarks;
    };
  marked = run (
    id:
    if id == "r" then
      [
        {
          name = "wall";
          admits = _: false;
        }
      ]
    else
      [ ]
  );
  open = run (_: [ ]);
in
{
  construct = [ "four-tier-value-channel-joined-to-provenance" ];
  check = asserts (
    marked.moved == [ ]
    && marked.received == "RD"
    && builtins.any (w: w.label == "tacks" && w.marks == [ "wall" ]) marked.withheld
    && open.moved == [ "T" ]
    && open.received == "T"
    && open.withheld == [ ]
  );
}
