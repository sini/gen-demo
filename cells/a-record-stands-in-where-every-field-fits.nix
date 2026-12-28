# `a-record-stands-in-where-every-field-fits` — gen-scope's `subtypeOf` over three records. `swatch`
# has a `length` and a `width`; `dyed` extends it along an `R` edge with a `dye`; `sample` has the same
# two names, its `width` a text. A record stands in for another when each field visible in the other is
# visible in it with a type that fits: `dyed` stands in for `swatch`, never the reverse, and `sample`
# does not. A function's argument is compared the other way round: `press`, which takes a `swatch`,
# stands in for `pin`, which takes a `dyed`, never the reverse. Red where the test compares names of
# the records' own fields alone: it takes no field order and no rule for the types.
{ asserts, genScope }:
let
  record = name: { inherit name; };
  takes = arg: { inherit arg; };
  decls = {
    swatch = {
      length = "int";
      width = "int";
    };
    dyed.dye = "str";
    sample = {
      length = "int";
      width = "str";
    };
    press.on = takes (record "swatch");
    pin.on = takes (record "dyed");
  };
  self =
    genScope.eval { }
      {
        children = _: _: { };
        imports = _: _: [ ];
        marks = _: _: [ ];
        edges-R = _: id: if id == "dyed" then [ "swatch" ] else [ ];
      }
      (
        genScope.mkRoots {
          parentGraph = genScope.graph.nodes (builtins.attrNames decls);
          inherit decls;
        }
      );
  fits =
    sub: super:
    genScope.subtypeOf {
      wf = genScope.wellFormed {
        alphabet = [ "R" ];
        expression = "R*";
      };
      order = genScope.labelOrder {
        alphabet = [ "R" ];
        layers = [ [ "R" ] ];
        endOfPath = -1;
      };
      # A boolean, or the pairs of records that must fit: an argument names its pair reversed.
      typeSubtype =
        { sub, super, ... }:
        if sub ? arg && super ? arg then
          [
            {
              sub = super.arg.name;
              super = sub.arg.name;
            }
          ]
        else
          sub == super;
    } self { inherit sub super; };
in
{
  construct = [ "a-record-stands-in-where-every-field-fits" ];
  check = asserts (
    fits "dyed" "swatch"
    && !(fits "swatch" "dyed")
    && !(fits "sample" "swatch")
    && fits "press" "pin"
    && !(fits "pin" "press")
    && fits "swatch" "swatch"
  );
}
