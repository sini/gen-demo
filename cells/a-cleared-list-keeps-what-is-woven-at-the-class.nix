# The knot weaves a mark for a shuttle, with a function at the class key, and lists a fringe. For bone somebody clears the
# list. The fringe is gone for bone and the mark stays: it is content of the class and no part of the list. Who forces the
# class takes the mark, and a knot that lists nothing leaves the default list of another definition alone.
{
  asserts,
  genAspects,
  genDelivery,
  genMerge,
  genRules,
  inputs,
  lib,
}:
let
  inherit
    (import ../fixtures/asked-for.nix {
      inherit
        genAspects
        genDelivery
        genMerge
        genRules
        inputs
        lib
        ;
    })
    names
    piece
    weave
    ;
  inherit (genMerge) mkDefault mkForce;
  mark = {
    weave = { shuttle, ... }: { marks = [ "mark-${shuttle}" ]; };
  };
  fringe = { shuttle, ... }: piece "fringe-${shuttle}";
  woven =
    members: at: first: second:
    (weave {
      inherit at members;
      pieces = [
        {
          pattern = { shuttle, ... }: names [ "knot" ];
          inherit fringe;
          knot = first;
        }
        { knot = second; }
      ];
    }).has;
  byBobbin = {
    includes = mkForce [ ];
    weave = { bobbin, ... }: { marks = [ "thread-${bobbin}" ]; };
  };
  byShuttle = { shuttle, ... }: piece "plain-${shuttle}";
  knot = { loom, ... }: mark // names [ "fringe" ];
  cleared = { shuttle, ... }: { includes = if shuttle == "bone" then mkForce [ ] else [ ]; };
  replace = {
    includes = mkForce [ ];
    weave = mkForce { marks = [ "plain" ]; };
  };
  forced =
    { shuttle, ... }: if shuttle == "bone" then { weave = mkForce { marks = [ "plain" ]; }; } else { };
in
{
  construct = [ "a-cleared-list-keeps-what-is-woven-at-the-class" ];
  check = asserts (
    woven [ "pattern" ] "chapel" knot cleared == "fringe-horn mark-bone mark-horn"
    && woven [ "pattern" ] "bone" knot cleared == "mark-bone"
    && woven [ "knot" ] "bone" knot cleared == "mark-bone"
    # cleared for the loom itself, and by a plain definition
    &&
      woven [ "knot" ] "chapel" knot ({ loom, ... }: { includes = mkForce [ ]; }) == "mark-bone mark-horn"
    && woven [ "knot" ] "chapel" knot { includes = mkForce [ ]; } == "mark-bone mark-horn"
    # On the bare path, plain definitions also keep the list and the class independent.
    &&
      woven [ "knot" ] "chapel" (mark // { includes = mkForce [ "fringe" ]; }) { }
      == "fringe-bone fringe-horn mark-bone mark-horn"
    &&
      woven [ "knot" ] "chapel" mark { includes = mkDefault [ "fringe" ]; }
      == "fringe-bone fringe-horn mark-bone mark-horn"
    # Only bone has a bobbin. Both shuttles get their own plain mark.
    && woven [ "knot" ] "horn" byBobbin byShuttle == "plain-horn"
    && woven [ "knot" ] "bone" byBobbin byShuttle == "plain-bone thread-silk"
    # bone's own class value takes the mark, and leaves the list
    && woven [ "pattern" ] "chapel" knot forced == "fringe-bone fringe-horn mark-horn plain"
    && woven [ "knot" ] "chapel" mark replace == "plain"
    && woven [ "knot" ] "chapel" replace mark == "plain"
    # When the loom asks directly, bone's override still leaves horn's own mark.
    && woven [ "knot" ] "chapel" ({ loom, ... }: mark) forced == "mark-horn plain"
    && woven [ "knot" ] "bone" ({ loom, ... }: mark) forced == "plain"
    && woven [ "knot" ] "horn" ({ loom, ... }: mark) forced == "mark-horn"
    # The winning definition may clear the class without supplying any new marks.
    && woven [ "knot" ] "chapel" mark { weave = mkForce null; } == ""
    &&
      woven [ "knot" ] "chapel" mark { weave = mkForce (genMerge.mkIf false { marks = [ "off" ]; }); }
      == ""
    && woven [ "knot" ] "chapel" (mark // { includes = [ (throw "lost fringe") ]; }) replace == "plain"
    &&
      woven [ "knot" ] "chapel" {
        includes = [ (throw "lost fringe") ];
        weave = genMerge.mkIf false mark.weave;
      } { includes = mkForce [ ]; } == ""
    # the knot lists nothing, so the default list stands
    &&
      woven [ "knot" ] "chapel" ({ loom, ... }: mark) (
        { loom, ... }: { includes = mkDefault [ "fringe" ]; }
      ) == "fringe-bone fringe-horn mark-bone mark-horn"
  );
}
