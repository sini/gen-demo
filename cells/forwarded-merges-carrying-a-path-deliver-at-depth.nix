# `forwarded-merges-carrying-a-path-deliver-at-depth` — gen-delivery's `forward` reads a merge ladder whose merge
# routes carry a path, 64 levels deep, to its value: the deepest target `l64` holds its own spool at the top and,
# `k` levels down under `sub`, exactly the spools of `l<64-k>`, `x<64-k>` and `y<64-k>`, each with its own thread.
# The same value is read before the path-context walk existed, more slowly, so this cell holds the value and the
# walk's cost is held by gen-delivery's `forward-merge-path`. The refusal half, an occurrence relayed to one
# target at two paths and refused BY NAME, is the row
# `ci/refusals/a-forwarded-occurrence-at-two-paths-is-refused-by-name.sh`.
{ asserts, mergesCarryingAPath }:
let
  inherit (mergesCarryingAPath) d read;
  # The receiver value k levels down under `sub`.
  at = k: if k == 0 then read else (at (k - 1)).sub;
  holds =
    k: names:
    builtins.attrNames (at k).spools == names && builtins.all (n: (at k).spools.${n}.thread == n) names;
  level =
    k:
    let
      s = toString (d - k);
    in
    holds k [
      "l${s}"
      "x${s}"
      "y${s}"
    ];
in
{
  construct = [ "forwarded-merges-carrying-a-path-deliver-at-depth" ];
  check = asserts (
    holds 0 [ "l${toString d}" ]
    && builtins.all level (builtins.genList (k: k + 1) d)
    && (at (d + 1)).spools == { }
  );
}
