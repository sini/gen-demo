{
  genAspects,
  genMerge,
  inputs,
}:
let
  cnf = import ../aspect-cnf.nix;
  read =
    plain:
    let
      tree =
        (genMerge.evalModuleTree { } [
          { options.aspects = (genAspects.mkAspectSchema cnf).mkAspectOption { }; }
          {
            aspects.gore = plain;
            aspects.hem.description = "hem";
          }
          { aspects.gore = genAspects.guard (genAspects.pred.has "loom") { nixos.enabled = true; }; }
        ]).config.aspects;
      fire =
        (genAspects.instanceOf cnf { } {
          aspect = "gore";
          context.loom = "l1";
          sources.loom = inputs.gen.lib.substrate.identity.hashIdentity "entity" [ "name" ] (_: "l1");
        } tree.gore).entry;
    in
    {
      inherit fire;
      other = tree.hem.description;
    };
in
{
  guardedPlain = {
    good = (read { description = "trim"; }).fire.description;
    bad = (read { nixso = "typo"; }).fire.nixso;
    other = (read { nixso = throw "unread"; }).other;
  };
}
