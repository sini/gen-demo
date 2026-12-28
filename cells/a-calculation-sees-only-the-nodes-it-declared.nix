# `a-calculation-sees-only-the-nodes-it-declared` — den-hoag-ai4ni. gen-memo hands a calculation
# (`recompute`) a store that holds the nodes it declares and no other (gen-memo's README, "What
# `recompute` may read"). `hem` declares `cuff` and also asks about `welt`, a node whose value is 10:
# `store.welt or 0` reads 0 and `store ? welt` reads false. A store that showed every node read 10
# and true, and after an edit to `welt` kept the old answer without a message, because reuse is
# decided from the declared dependencies alone. The declared read is the control: `store.cuff` reads 1.
#
# An engine of the caller's own puts its own fields on the accessor, not on the store: a field laid on
# the store (`view // { limit = 5; }`) does not arrive, so `store.limit or 99` reads 99, while one laid
# on the accessor (`accessor // { limit = 5; }`) reads 5. The corpus brings the reference scheduler's
# five lines, in the `listToAttrs` form, as `drv-bearing-node-value` does.
#
# Not asserted: `store.welt` written bare is Nix's own `attribute 'welt' missing`, which
# `builtins.tryEval` does not catch (ADR-0025's narrow exception), so no check cell can hold it.
# Red with a gen-memo whose store shows every node: there it reads 10, true and 5.
{
  asserts,
  genMemo,
  lib,
}:
let
  # `extend` is where an engine of its own adds a field: `plain` adds none.
  engineWith = extend: {
    schedule =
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
        builtins.listToAttrs (
          map (id: {
            name = id;
            value = if isClean id then base.${id} else extend recompute accessor view id;
          }) domain
        )
      );
  };
  plain =
    recompute: accessor: view: id:
    recompute accessor view id;
  onTheStore =
    recompute: accessor: view: id:
    recompute accessor (view // { limit = 5; }) id;
  onTheAccessor =
    recompute: accessor: view: id:
    recompute (accessor // { limit = 5; }) view id;

  # hem -> cuff; `welt` is a node, and `hem` does not declare it.
  accessor = {
    nodes = [
      "cuff"
      "hem"
      "welt"
    ];
    dependencies = id: { hem = [ "cuff" ]; }.${id} or [ ];
    nodeData =
      id:
      {
        cuff = 1;
        hem = 0;
        welt = 10;
      }
      .${id};
  };
  # What `hem` answers when it reads `ask`; every other node answers its own data.
  hemReads =
    extend: ask:
    (genMemo.evaluate { } (engineWith extend) {
      inherit accessor;
      recompute =
        acc: store: id:
        if id == "hem" then ask acc store else acc.nodeData id;
      hashOf = v: builtins.hashString "sha256" (builtins.toJSON v);
    }).store.hem;
in
{
  construct = [ "a-calculation-sees-only-the-nodes-it-declared" ];
  check = asserts (
    hemReads plain (_: store: store.cuff) == 1
    && hemReads plain (_: store: store.welt or 0) == 0
    && !(hemReads plain (_: store: store ? welt))
    && hemReads onTheStore (_: store: store.limit or 99) == 99
    && hemReads onTheAccessor (acc: _: acc.limit or 99) == 5
  );
}
