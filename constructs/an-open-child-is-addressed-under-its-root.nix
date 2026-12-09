# ── AN OPEN CHILD IS A ROOT OF ITS OWN, ADDRESSED UNDER ITS CALL'S POSITION (gen-merge + gen-aspects) ──
# An include element `o` of aspect `seam` declares an option `pleat`: nixpkgs' `attrsOf` over gen-aspects' aspect
# submodule, its merge overridden to itself, so the foreign merge folds each child (an open child, ADR-0012's
# exception). Inside the child `pleat.n`, a nested aspect spelled `aspects.seam` holds one unnamed include element.
# Spelled in the root grammar alone, that element's declaration address (`a:1`, `aspects`, `seam`, `includes`, 0)
# is `o`'s own, so the two would mint one identity; the open child's addresses sit under `{ open = <loc>; }`, the
# call's position, so the element is a declaration of its own. `yoke`, an unnamed sibling of `o` declared by an
# anonymous import, is the control: distinct from both, at its own address.
{
  genAspects,
  genMerge,
  inputs,
}:
let
  NT = inputs.nixpkgs.lib.types;
  open =
    a:
    a
    // {
      merge = loc: defs: a.merge loc defs;
      substSubModules = m: open (a.substSubModules m);
    };
  read =
    (genMerge.evalModuleTree { } [
      ((genAspects.mkAspectSchema { }).mkAspectModule { })
      {
        config.aspects.seam.includes = [
          {
            options.pleat = genMerge.mkOption {
              type = open (NT.attrsOf (genAspects.aspectSubmodule { }));
              default = { };
            };
            config.description = "o";
            config.pleat.n.aspects.seam.includes = [ { description = "tuck"; } ];
          }
        ];
      }
      { imports = [ { config.aspects.seam.includes = [ { description = "yoke"; } ]; } ]; }
    ]).config.aspects;
  byDesc = d: builtins.head (builtins.filter (e: (e.description or null) == d) read.seam.includes);
  o = byDesc "o";
  tuck = builtins.head o.pleat.n.aspects.seam.includes;
  yoke = byDesc "yoke";
  idOf = e: { inherit (e) key id_hash; };
in
{
  openRootIds = {
    o = idOf o;
    tuck = idOf tuck;
    yoke = idOf yoke;
  };
}
