{ genScope }:
let
  make =
    hosts: qualify:
    genScope.eval (if qualify then { inherit (genScope) parseParent; } else { })
      {
        children = _: _: { };
        owner = self: id: (self.node id).decls.owner;
      }
      (
        genScope.mkRoots {
          kinds = genScope.mkKinds [
            (genScope.mkKind { } "job")
            (genScope.mkKind {
              below = [ "job" ];
              spawns.job = {
                produced = "job";
                builder = _: id: { ${if qualify then "backup@${id}" else "backup"}.decls.owner = id; };
              };
            } "host")
          ];
          parentGraph = genScope.graph.nodes hosts;
          decls = builtins.listToAttrs (
            map (name: {
              inherit name;
              value = { };
            }) hosts
          );
          kindById = builtins.listToAttrs (
            map (name: {
              inherit name;
              value = "host";
            }) hosts
          );
        }
      );
  hosts = [
    "db"
    "web"
  ];
  placed = make hosts true;
in
{
  spawnClaims = {
    single = (make [ "db" ] false).get "backup" "owner";
    ambiguous = (make hosts false).get "backup" "owner";
    byHost = map (host: placed.get "backup@${host}" "owner") hosts;
  };
}
