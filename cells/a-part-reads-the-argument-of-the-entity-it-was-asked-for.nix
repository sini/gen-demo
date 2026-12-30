# `a-part-reads-the-argument-of-the-entity-it-was-asked-for`: `hem`, a function of the bobbin, includes a function
# of `tension`. `pewter` declares `taut`, its bobbin `spool` declares `slack`, its bobbin `reel` none.
# Listed by `pewter` the part runs for each bobbin and reads `taut` in both; listed by `spool` it reads
# `slack`. `damask` declares none, so the part it reaches gives nothing there, though its bobbin
# `skein` declares one. The module at the class key names `tension` too: at `damask` its stitches are served
# and its `gauge`, the option that reads the tension, is refused. RED where an argument is read at the bobbin
# reached: `pewter` holds `spool-slack`, and `damask` holds `skein-slack`. RED where a module is refused for
# naming what it does not read: `damask` holds nothing.

{
  asserts,
  askedForArguments,
}:

{
  construct = [ "a-part-reads-the-argument-of-the-entity-it-was-asked-for" ];
  check = asserts (
    askedForArguments == {
      pewter = {
        stitches = [
          "hem-reel"
          "hem-spool"
          "reel-taut"
          "seam-reel"
          "seam-spool"
          "spool-taut"
        ];
        gauge = [
          "taut"
          "taut"
        ];
      };
      spool = {
        stitches = [
          "hem-spool"
          "seam-spool"
          "spool-slack"
        ];
        gauge = [ "slack" ];
      };
      damask = {
        stitches = [
          "hem-skein"
          "seam-skein"
        ];
        gauge = "refused";
      };
    }
  );
}
