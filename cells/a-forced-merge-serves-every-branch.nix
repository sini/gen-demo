# `a-forced-merge-serves-every-branch`. Red before the landing: the force wrapped the joined merge, so
# `stitches` reached the list fold as the merge marker and the read aborted, `welt` was served the marker
# itself, and the override-73 pair counted one definition.
{ asserts, fmsRead }:
{
  construct = [ "a-forced-merge-serves-every-branch" ];
  check = asserts (
    fmsRead == {
      stitches = [
        "pewter"
        "damask"
      ];
      welt = {
        hem = 1;
        seam = 2;
      };
      gusset = {
        hem = 1;
        seam = 2;
      };
      gussetFiles = [
        "pair"
        "pair"
      ];
    }
  );
}
