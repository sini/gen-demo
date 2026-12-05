# shellcheck shell=bash
# ── grammar-l1-renamed-exports -- the grammar's L1 renames serve under their successors
#    (den-hoag-7gp66 L1: R10 rule 3 and R8) ──
# gen-types' checkers are `checkedListOf`/`checkedAttrsOf`/`checkedOption` (gen-merge keeps
# `listOf`/`attrsOf` for its option types), gen-select's disjunction is `anyOf` (gen-prelude
# keeps `any`), gen-product's addressing doors are `nodeAt`/`nodeCoordinates` and its display helper is
# `show.node`, a nested export (den-hoag-o6b81). The old names are no
# published names (den-hoag-ufv7b): each planted arm reaches one and meets the evaluator's
# missing-attribute error, not a library refusal. The unplanted arm builds through every successor and asserts a STDOUT
# VALUE (each arm's value is a string, as `nix eval --raw` coerces it), so a library that refused
# everything cannot pass it. Every addressing is bound in the prelude: a `}` inside a
# `${row/BODY/...}` replacement would end the expansion early.
row_grammar_l1_renamed_exports='let
  gen = (builtins.getFlake (toString ./.)).inputs.gen;
  inherit (gen.lib.substrate) select product graph;
  inherit (gen.lib.modules) types;
  reg = { sharp = { id_hash = "sharp"; name = "sharp"; }; };
  space = product.productN "cartesian" [ { dim = "needle"; graph = graph.fromRegistry { } (_: _: [ ]) reg; } ];
  green = builtins.toJSON [
    ((types.checkedListOf types.int).verify [ 1 ] == null)
    ((types.checkedAttrsOf types.int).verify { a = 1; } == null)
    ((types.checkedOption types.int).verify null == null)
    (select.anyOf [ select.star ]).__sel
    (product.coordsOf sharpAt space).needle.name
    (map (c: c.needle.name) (product.nodeCoordinates space))
    (product.show.node sharpCoords space)
  ];
  sharpCoords = builtins.head (product.nodeCoordinates space);
  sharpAt = product.nodeAt { needle = reg.sharp; } space;
  plantedListOf = types.listOf types.int;
  plantedAttrsOf = types.attrsOf types.int;
  plantedAttrs = types.attrs;
  plantedAny = select.any [ select.star ];
  plantedCell = product.cell { needle = reg.sharp; } space;
  plantedCells = product.cells space;
  plantedShowCell = product.show.cell sharpCoords space;
in BODY'
check "T5 grammar-l1-renamed-exports unplanted (every successor answers)" \
  "${row_grammar_l1_renamed_exports/BODY/green}" 0 "" "$tmpdir/grammar-l1-renamed-exports-green.err" \
  '[true,true,true,"any","sharp",["sharp"],"needle=sharp"]'
check "T5 grammar-l1-renamed-exports planted   (gen-types' listOf is no published name: the evaluator names the missing attribute)" \
  "${row_grammar_l1_renamed_exports/BODY/plantedListOf}" 1 \
  "attribute 'listOf' missing" "$tmpdir/grammar-l1-renamed-exports-plantedListOf-red.err"
check "T5 grammar-l1-renamed-exports planted   (gen-types' attrsOf is no published name: the evaluator names the missing attribute)" \
  "${row_grammar_l1_renamed_exports/BODY/plantedAttrsOf}" 1 \
  "attribute 'attrsOf' missing" "$tmpdir/grammar-l1-renamed-exports-plantedAttrsOf-red.err"
check "T5 grammar-l1-renamed-exports planted   (gen-types' attrs is no published name: the evaluator names the missing attribute)" \
  "${row_grammar_l1_renamed_exports/BODY/plantedAttrs}" 1 \
  "attribute 'attrs' missing" "$tmpdir/grammar-l1-renamed-exports-plantedAttrs-red.err"
check "T5 grammar-l1-renamed-exports planted   (gen-select's any is no published name: the evaluator names the missing attribute)" \
  "${row_grammar_l1_renamed_exports/BODY/plantedAny}" 1 \
  "attribute 'any' missing" "$tmpdir/grammar-l1-renamed-exports-plantedAny-red.err"
check "T5 grammar-l1-renamed-exports planted   (gen-product's cell is no published name: the evaluator names the missing attribute)" \
  "${row_grammar_l1_renamed_exports/BODY/plantedCell}" 1 \
  "attribute 'cell' missing" "$tmpdir/grammar-l1-renamed-exports-plantedCell-red.err"
check "T5 grammar-l1-renamed-exports planted   (gen-product's cells is no published name: the evaluator names the missing attribute)" \
  "${row_grammar_l1_renamed_exports/BODY/plantedCells}" 1 \
  "attribute 'cells' missing" "$tmpdir/grammar-l1-renamed-exports-plantedCells-red.err"
check "T5 grammar-l1-renamed-exports planted   (gen-product's show.cell is no published name: the evaluator names the missing attribute)" \
  "${row_grammar_l1_renamed_exports/BODY/plantedShowCell}" 1 \
  "attribute 'cell' missing" "$tmpdir/grammar-l1-renamed-exports-plantedShowCell-red.err"
