# shellcheck shell=bash
# ── row 166 -- an unknown argument at gen-select's `mkContext` doors and root entry is refused BY NAME,
#    catchably (closed-formals convention; ADR-0025 item 1) ──
# The three adapters' `mkContext` doors (product, scope, registry) and gen-select's root entry each had
# a native closed attrset pattern, so an argument outside it aborted UNCATCHABLY (`called with
# unexpected argument`), in Nix's words and not the door's. The doors now go through gen-prelude's
# `door`, and the root opens its pattern and checks its arguments with its own `prelude.checkOptions`
# against its own formals before any other dependency is forced. The same violation then names the
# door, the argument and the accepted set, and `builtins.tryEval` sees it. The planted names are the
# retired `cellIds` (product, the old name of `nodeIds`), the retired `get` (scope) and the misspelt
# `kindfor` (registry, whose option is `kindFor`). Each door's unplanted arm reads a node's data
# through the constructed context and asserts it; the arms differ by the one field. The root is
# reached through the hub's pinned gen-select input with `dep` and `wire` stubbed and `src` throwing,
# so no arm fetches.
row_unknown_option_on_gen_selects_mkcontext_doors='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  sel = gen.lib.substrate.select;
  records = {
    product = {
      nodeIds = [ "warp" ];
      coordsFor = _: { };
    };
    scope = {
      node = id: {
        inherit id;
        kind = "host";
        parent = null;
      };
      childrenIds = _: [ ];
    };
    registry = {
      nodes = [ "weft" ];
      data = _: { shade = "indigo"; };
      parent = _: null;
    };
  };
  probe = { product = "warp"; scope = "selvage"; registry = "weft"; };
  read = door: extra: (sel.adapters.${door}.mkContext (records.${door} // extra)).data probe.${door};
  green = door: builtins.toJSON (read door { });
  red = door: field: builtins.toJSON (read door { ${field} = 1; });
  caught = door: field: if (builtins.tryEval (builtins.deepSeq (read door { ${field} = 1; }) true)).success then "ADMITTED" else "CAUGHT";
  apply =
    extra:
    import gen.inputs.gen-select (
      {
        prelude = gen.lib.substrate.prelude;
        dep = segs: segs;
        wire = args: args;
        src = _: throw "a root entry row must not fetch";
      }
      // extra
    );
  rootGreen = builtins.toJSON (builtins.attrNames (apply { }).deps);
  rootRed = builtins.deepSeq (apply { bogus = 1; }) "ADMITTED";
  rootCaught = if (builtins.tryEval (builtins.deepSeq (apply { bogus = 1; }) true)).success then "ADMITTED" else "CAUGHT";
in BODY'
check "T5 unknown-option-on-gen-selects-mkcontext-doors-product unplanted (the product door given only its accepted fields constructs a context)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/green \"product\"}" 0 "" "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-product-green.err" '{"__coords":{},"__identity":null}'
check "T5 unknown-option-on-gen-selects-mkcontext-doors-product planted   (the retired cellIds on the product door is refused BY NAME)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/red \"product\" \"cellIds\"}" 1 \
  "gen-select.adapters.product.mkContext: 'cellIds' is not an option of this door; the options are closed (accepted: 'nodeIds', 'coordsFor', 'dataFor', 'parent', 'inFlight', 'kinds') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-product-red.err"
check "T5 unknown-option-on-gen-selects-mkcontext-doors-product catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/caught \"product\" \"cellIds\"}" 0 "" "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-product-catch.err" 'CAUGHT'
check "T5 unknown-option-on-gen-selects-mkcontext-doors-scope unplanted (the scope door given only its accepted fields constructs a context)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/green \"scope\"}" 0 "" "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-scope-green.err" '{"__identity":null,"kind":"host"}'
check "T5 unknown-option-on-gen-selects-mkcontext-doors-scope planted   (the retired get on the scope door is refused BY NAME)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/red \"scope\" \"get\"}" 1 \
  "gen-select.adapters.scope.mkContext: 'get' is not an option of this door; the options are closed (accepted: 'node', 'childrenIds', 'project', 'entryFor', 'inFlight') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-scope-red.err"
check "T5 unknown-option-on-gen-selects-mkcontext-doors-scope catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/caught \"scope\" \"get\"}" 0 "" "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-scope-catch.err" 'CAUGHT'
check "T5 unknown-option-on-gen-selects-mkcontext-doors-registry unplanted (the registry door given only its accepted fields constructs a context)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/green \"registry\"}" 0 "" "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-registry-green.err" '{"__identity":null,"shade":"indigo"}'
check "T5 unknown-option-on-gen-selects-mkcontext-doors-registry planted   (the misspelt kindfor on the registry door is refused BY NAME)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/red \"registry\" \"kindfor\"}" 1 \
  "gen-select.adapters.registry.mkContext: 'kindfor' is not an option of this door; the options are closed (accepted: 'nodes', 'data', 'parent', 'kind', 'entryFor', 'kindFor', 'inFlight') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-registry-red.err"
check "T5 unknown-option-on-gen-selects-mkcontext-doors-registry catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/caught \"registry\" \"kindfor\"}" 0 "" "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-registry-catch.err" 'CAUGHT'
check "T5 unknown-option-on-gen-selects-mkcontext-doors-root unplanted (the root given only its declared arguments wires its dependencies)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/rootGreen}" 0 "" "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-root-green.err" '["algebra","prelude"]'
check "T5 unknown-option-on-gen-selects-mkcontext-doors-root planted   (an unknown argument at the gen-select root is refused BY NAME, before any fetch)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/rootRed}" 1 \
  "gen-select: 'bogus' is not an option of this door; the options are closed (accepted: 'algebra', 'dep', 'inputs', 'prelude', 'src', 'wire') (in prelude.checkOptions)" \
  "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-root-red.err"
check "T5 unknown-option-on-gen-selects-mkcontext-doors-root catchable  (the refusal is caught by tryEval, not an uncatchable formal-mismatch abort)" \
  "${row_unknown_option_on_gen_selects_mkcontext_doors/BODY/rootCaught}" 0 "" "$tmpdir/unknown-option-on-gen-selects-mkcontext-doors-root-catch.err" 'CAUGHT'
