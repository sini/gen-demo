# `an-open-childs-include-element-is-not-its-hosts-identity` — an-open-child-is-addressed-under-its-root. The
# include element `o` and the unnamed include element `tuck` declared inside `o`'s own open child are two
# declarations, so two keys and two minted ids; `tuck`'s key is addressed under its open child's root, asserted by
# shape (the segment opens on `{"open":`), never by a literal id. The sibling `yoke` is distinct from both.
# Red where the open child's addresses are spelled in the root grammar alone: `tuck` mints `o`'s id.
{ asserts, openRootIds }:
let
  inherit (openRootIds) o tuck yoke;
  segment = k: builtins.head (builtins.match "seam/includes/(.*)" k);
in
{
  construct = [ "an-open-child-is-addressed-under-its-root" ];
  check = asserts (
    o.key != tuck.key
    && o.id_hash != tuck.id_hash
    && builtins.substring 0 9 (segment tuck.key) == ''[{"open":''
    && builtins.substring 0 2 (segment o.key) == ''["''
    && yoke.id_hash != o.id_hash
    && yoke.id_hash != tuck.id_hash
  );
}
