# `a-source-swap-reaches-its-reader` — two edits that JSON cannot show still reach their reader. `reel`
# holds a source and `bobbin` reads it. First the source is a fixed-output store path whose builder
# changes: the text is the same and its context names another `.drv`, which `bobbin` lists. Then it is
# a file, swapped for an equal file in another folder, and `bobbin` names the folder. The memo plane
# gives what a fresh evaluation gives, through `propagateEager` and through `propagate`. Controls: the
# two texts are equal, the two files are equal, and an edit to the same source leaves `reel`'s hash as
# it was. Red where the hash drops the context and the folder: `bobbin` keeps its old answer.
#
# The corpus brings the reference scheduler's five lines, as `drv-bearing-node-value` does.
{
  asserts,
  genMemo,
  lib,
}:
let
  engine.schedule =
    {
      accessor,
      domain,
      base,
      recompute,
      isClean,
    }:
    lib.fix (
      s:
      let
        view = base // s;
      in
      lib.genAttrs domain (id: if isClean id then base.${id} else recompute accessor view id)
    );
  spunBy =
    builder:
    "${derivation {
      name = "gen-demo-reel";
      system = "x86_64-linux";
      inherit builder;
      outputHashMode = "flat";
      outputHashAlgo = "sha256";
      outputHash = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855";
    }}";
  spun = {
    old = spunBy "/bin/spindle";
    new = spunBy "/bin/wheel";
    read = s: builtins.attrNames (builtins.getContext s);
  };
  filed = {
    old = ../fixtures/same-content/one/label.nix;
    new = ../fixtures/same-content/two/label.nix;
    read = p: baseNameOf (dirOf p);
  };
  # `bobbin`'s answer after `old` becomes `new`, by both drivers and afresh; and `reel`'s hash before
  # and after an edit that changes nothing.
  swapped =
    {
      old,
      new,
      read,
    }:
    let
      at =
        source:
        genMemo.evaluate { } engine {
          accessor = {
            nodes = [
              "bobbin"
              "reel"
            ];
            dependencies = id: if id == "bobbin" then [ "reel" ] else [ ];
            nodeData = _: source;
            parent = _: null;
          };
          recompute =
            accessor: store: id:
            if id == "reel" then accessor.nodeData id else read store.reel;
          hashOf =
            v:
            if builtins.isPath v then
              builtins.hashFile "sha256" v
            else
              builtins.hashString "sha256" (builtins.toJSON v);
        };
      eager = source: genMemo.propagateEager engine (at old) { reel = source; };
    in
    {
      warm = [
        (eager new).store.bobbin
        (genMemo.propagate engine (genMemo.applyDelta (at old) "reel" new)).store.bobbin
      ];
      fresh = (at new).store.bobbin;
      moves = (at old).store.bobbin != (at new).store.bobbin;
      still = (eager old).trace.reel.hash == (at old).trace.reel.hash;
    };
  reaches =
    source:
    let
      s = swapped source;
    in
    s.warm == [
      s.fresh
      s.fresh
    ];
  controls = source: (swapped source).moves && (swapped source).still;
in
{
  construct = [ "a-source-swap-reaches-its-reader" ];
  check = asserts (
    reaches spun
    && reaches filed
    && spun.old == spun.new
    && builtins.readFile filed.old == builtins.readFile filed.new
    && controls spun
    && controls filed
  );
}
