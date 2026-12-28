# ── A DISPATCH GROUP REACHES ITS FIXPOINT BEFORE THE NEXT GROUP OPENS ──
# `pinning` finds `chalk` from `cloth`, then `basted` from `chalk`: two steps of one group. `cutting`
# marks `raw` only where `basted` is absent. `iterate` settles `pinning` first, so `raw` is never
# written; iterating the whole dispatch would write it in the first round and keep it. With all three
# rules in ONE group the answer would depend on which fires first, and the rule is refused by name.
# The same call without `iterate` or `once` is refused too: it passes facts on, so it says how a group runs.
{ genDispatch, genScope }:
let
  cbgKeys =
    names:
    builtins.listToAttrs (
      map (name: {
        inherit name;
        value = false;
      }) names
    );
  cbgRule =
    group: identity: needs: absent: writes:
    genDispatch.mkProduction
      {
        inherit group identity;
        nac = if absent == [ ] then null else cbgKeys absent;
      }
      (cbgKeys needs)
      (
        _id: _ctx: [
          {
            __action = group;
            key = writes;
          }
        ]
      );
  # gen-scope's circular attribute as the iterator: one node, one attribute, the carrier's order is
  # "every key kept", its height the number of keys the rules can write.
  cbgToFixpoint =
    step: from:
    (genScope.eval { }
      {
        children = _self: _id: { };
        imports = _self: _id: [ ];
        settled = genScope.circular {
          carrier = {
            bottom = from;
            leq = a: b: builtins.all (k: b ? ${k} && b.${k} == a.${k}) (builtins.attrNames a);
            height = 3;
            quotient = false;
          };
        } (_self: _id: step);
      }
      (
        genScope.mkRoots {
          parentGraph = genScope.graph.node "table";
          decls.table = { };
        }
      )
    ).get
      "table"
      "settled";
  cbgRunWith =
    mode: groupOrder: rules:
    builtins.attrNames
      (genDispatch.dispatch
        (
          {
            extract =
              acts:
              builtins.listToAttrs (
                map (a: {
                  name = a.key;
                  value = true;
                }) (builtins.concatLists (builtins.attrValues acts))
              );
            combine = ctx: delta: ctx // delta;
          }
          // mode
        )
        {
          inherit rules groupOrder;
          id = "table";
          context.cloth = true;
          match = genDispatch.fromFunctionMatch;
          classify = a: a.__action;
        }
      ).context;
  cbgRun = cbgRunWith { iterate = cbgToFixpoint; };
  cbgPinning = [
    (cbgRule "pinning" "chalk-the-cloth" [ "cloth" ] [ ] "chalk")
    (cbgRule "pinning" "baste-the-chalk" [ "chalk" ] [ ] "basted")
  ];
  cbgReverse = xs: builtins.foldl' (acc: x: [ x ] ++ acc) [ ] xs;
  cbgSplit = cbgPinning ++ [ (cbgRule "cutting" "leave-raw" [ "cloth" ] [ "basted" ] "raw") ];
  cbgOneGroup = cbgPinning ++ [ (cbgRule "pinning" "leave-raw" [ "cloth" ] [ "basted" ] "raw") ];
in
{
  cbgRead = {
    settled = cbgRun [ "pinning" "cutting" ] cbgSplit;
    reversed = cbgRun [ "pinning" "cutting" ] (cbgReverse cbgSplit);
    oneGroupRefused =
      !(builtins.tryEval (builtins.deepSeq (cbgRun [ "pinning" "cutting" ] cbgOneGroup) true)).success;
    noModeRefused =
      !(builtins.tryEval (builtins.deepSeq (cbgRunWith { } [ "pinning" "cutting" ] cbgSplit) true))
      .success;
    # `once` fires each group once, so `basted` is missed and `raw` is written
    firedOnce = cbgRunWith { once = true; } [ "pinning" "cutting" ] (cbgReverse cbgSplit);
    # the control: one group whose absence nothing in the group writes is served
    oneGroupControl = cbgRun [ "pinning" "cutting" ] (
      cbgPinning ++ [ (cbgRule "pinning" "leave-raw" [ "cloth" ] [ "felled" ] "raw") ]
    );
  };
}
