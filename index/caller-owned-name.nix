{
  title = "a caller-owned name composes a copied nixpkgs declaration";
  adr = "0039, 0034";
  what = "`a-caller-owned-name-composes-a-copied-nixpkgs-declaration`: gen-schema's `mkInstanceRegistry { nameOption = \"caller\"; extraModules = [ copied ]; }` over the invented kind `skein`, where `copied` is a nixpkgs submodule's `options.name` (`default = name`, a description), serves `hank` with `name` = \"hank\" at the `id_hash` Schema's own declaration mints, and reflects the caller's description; the same module with the knob omitted is refused (two declarations both state `default`), the open parity row an explicit ownership choice does not close";
}
