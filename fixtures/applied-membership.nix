{
  roster,
  deliverySrc,
  label,
  width,
  demand,
}:
let
  inherit (roster) aspects rules merge;
  delivery = import deliverySrc {
    inherit (roster)
      aspects
      prelude
      graph
      identity
      algebra
      ;
    scope = roster.scope // {
      wellFormed = args: builtins.trace label (roster.scope.wellFormed args);
    };
  };
  cnf = {
    nodeKinds = [
      "thimble"
      "host"
    ];
    keySemantics.nixos.category = "class";
    moduleArgs = {
      lib = true;
      config = true;
      options = true;
      pkgs = true;
      modulesPath = true;
      aspect = true;
    };
    aspectModules = [ (rules.lambdasMount "lambdas") ];
  };
  schema = aspects.mkAspectSchema cnf;
  doorArgs = {
    inherit cnf;
    declared = cnf.nodeKinds;
  };
  load = rules.defunctionalize (
    doorArgs
    // {
      key = "shared";
      lambdasPath = [ "lambdas" ];
      aspectPaths = [ [ "aspects" ] ];
    }
  );
  projection = cnf // {
    elementSemantics.conditional = { };
    ref = rules.mkApply (doorArgs // { inherit (config) lambdas; });
  };
  request =
    host: aspect: includes:
    aspects.includeElement projection.elementSemantics "conditional" {
      request = {
        entity = host.target;
        view = "contained";
        inherit aspect;
        negative = false;
      };
      guard = aspects.guard (aspects.pred.eq [ "answer" ] true) { inherit includes; };
    };
  declaration.aspects = {
    shared.includes = [
      "vz/pod"
      ({ host, ... }: {
        includes = [
          (request host "probeX" [
            "probeX"
            "marker"
          ])
          (request host "marker" [ "second" ])
        ];
      })
    ];
    vz.pod.nixos = { host, ... }: { marks = [ (if host.hasAspect "probeX" then "yes" else "no") ]; };
    via.includes = [ "probeX" ];
    probeX.description = "structural";
    marker.nixos.marks = [ "fired" ];
    second.nixos.marks = [ "second" ];
  };
  config =
    (merge.evalModuleTree { } [
      { options.schema = schema.schemaOption; }
      (schema.mkAspectModule { })
      {
        options.lambdas = rules.lambdas;
        config._module.args.pkgs = "PKGS";
      }
      (load declaration)
    ]).config;
  src = name: "entity:" + builtins.hashString "sha256" name;
  roots = {
    iceberg = [ "shared" ];
    igloo = [
      "shared"
      "via"
    ];
    tux = [ ];
  }
  // builtins.listToAttrs (
    builtins.genList (i: {
      name = "extra${toString i}";
      value =
        if builtins.bitAnd i 1 == 0 then
          [
            "shared"
            "via"
          ]
        else
          [ "shared" ];
    }) width
  );
  rows = builtins.mapAttrs (name: members: {
    inherit members;
    sources =
      if name == "tux" then
        {
          host = src "iceberg";
          user = src name;
        }
      else
        { host = src name; };
  }) roots;
  membership = {
    inherit rows;
    suppliers = builtins.listToAttrs (
      map (name: {
        name = src name;
        value =
          if name == "tux" then
            { user = { }; }
          else
            {
              host =
                if
                  name == "igloo"
                  && builtins.elem demand [
                    "isolated"
                    "poison"
                  ]
                then
                  throw "IGLOO"
                else
                  {
                    inherit name;
                    target = src name;
                    hasAspect = projected.membership.ask name;
                  };
            };
      }) (builtins.attrNames rows)
    );
    containment = builtins.mapAttrs (name: _: {
      parent = if name == "tux" then "iceberg" else null;
      key = if name == "tux" then "user" else "host";
      identity = src name;
      marked = false;
      bindings = { };
    }) rows;
    routes = { };
    cuts = [ ];
    external = [ ];
    tag = "conditional";
  };
  projected = delivery.project {
    inherit membership;
    selectNodes = _: builtins.mapAttrs (_: row: { aspects = row.members; }) rows;
    order = "preorder";
  } projection config;
  read =
    name:
    builtins.sort builtins.lessThan
      (merge.evalModuleTree { } (
        [
          {
            options.marks = merge.mkOption {
              type = merge.types.listOf merge.types.str;
              default = [ ];
            };
          }
        ]
        ++ (projected.nodes.${name}.classes.nixos or [ ])
      )).config.marks;
  names =
    if demand == "positive" then
      [ "igloo" ]
    else if demand == "two" then
      [
        "iceberg"
        "igloo"
        "iceberg"
      ]
    else if demand == "isolated" then
      [ "iceberg" ]
    else
      builtins.attrNames rows;
  expected =
    name:
    if name == "tux" then
      [ ]
    else if builtins.elem "via" roots.${name} then
      [
        "fired"
        "second"
        "yes"
      ]
    else
      [ "no" ];
in
if demand == "lazy" then
  projected.membership.verdict "igloo" "marker"
else
  assert map read names == map expected names;
  builtins.length names
