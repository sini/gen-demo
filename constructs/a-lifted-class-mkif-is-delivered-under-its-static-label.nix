# ── a lifted class-key `mkIf` is delivered under its static label (gen-aspects + gen-delivery;
# den-hoag-ciixa arm R). `welt`'s guarded body holds the class value gen-rules' `liftOf` emits for a
# class closure written under `nixos = mkIf true …`: `mkIf true { imports = [ F ]; }`, `F` a functor
# module reading `pkgs`. The instance relation fires it at the `spool` host and the delivery hands the
# fired value to a terminal. The mint discharges the class-root `mkIf` and labels the value in place, so
# the terminal reads `welt`'s marker under the static fold's label `<file>, via option <loc>.nixos`;
# `weltOff`'s `mkIf false` delivers nothing. Before, the `mkIf` reached the terminal whole and was pushed
# down onto `imports`, which the module system refuses. The lift is written in its emitted shape: a
# gen-rules door node at an include position is not an aspect the delivery's instance relation holds.
{
  genAspects,
  genDelivery,
  genMerge,
}:
let
  inherit (genAspects) guard pred;
  inherit (genMerge) mkIf;
  t = genMerge.types;
  cnf.keySemantics.nixos.category = "class";
  # gen-rules `liftOf`'s emitted class value, `wrap { imports = [ F ]; }`, with `F` the lifted closure as
  # a functor module over the module arguments
  lift = wrap: {
    nixos = wrap {
      imports = [
        {
          __functionArgs.pkgs = false;
          __functor = _: { pkgs, ... }: { marker = "welt-${pkgs}"; };
        }
      ];
    };
  };
  values =
    (genMerge.evalModuleTree { } [
      ((genAspects.mkAspectSchema cnf).mkAspectModule { })
      {
        options.hosts = genMerge.mkOption {
          type = t.attrsOf t.raw;
          default = { };
        };
      }
      {
        _file = "/gen-demo/welt.nix";
        aspects.welt = guard (pred.has "bobbin") (lift (mkIf true));
        aspects.weltOff = guard (pred.has "bobbin") (lift (mkIf false));
      }
      {
        hosts.spool.aspects = [ "welt" ];
        hosts.reel.aspects = [ "weltOff" ];
      }
    ]).config;
  src = n: "entity:${builtins.hashString "sha256" n}";
  projection = genDelivery.project {
    selectNodes = _: values.hosts;
    instances =
      genAspects.instancesFor cnf values.aspects
        {
          suppliers = builtins.listToAttrs (
            map (h: {
              name = src h;
              value.bobbin = h;
            }) (builtins.attrNames values.hosts)
          );
          containment = { };
          cuts = { };
        }
        (
          builtins.mapAttrs (h: v: {
            members = v.aspects;
            sources.bobbin = src h;
          }) values.hosts
        );
  } cnf values;
  # the delivered class values read by a terminal: the marker and the labels it was defined under
  terminal =
    h:
    let
      r = genMerge.evalModuleTree { } (
        [
          {
            options.marker = genMerge.mkOption {
              type = t.str;
              default = "none";
            };
          }
          { config._module.args.pkgs = "P"; }
        ]
        ++ projection.nodes.${h}.classes.nixos or [ ]
      );
    in
    {
      inherit (r.config) marker;
      files = r.options.marker.files;
    };
in
{
  liftedLabelSpool = terminal "spool";
  liftedLabelReel = terminal "reel";
}
