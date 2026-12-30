# A foreign fold serves real child values. Only the native key supplies an address.
{ asserts, foreignChildren }:
let
  inherit (foreignChildren)
    native
    unique
    coerced
    called
    ;
  refused = child: !(builtins.tryEval (builtins.deepSeq child.addresses null)).success;
in
{
  construct = [ "a-foreign-merge-serves-the-value-without-a-declaration-address" ];
  check = asserts (
    map (v: v.x) [
      native
      unique
      coerced
      called
    ] == [
      7
      7
      7
      7
    ]
    &&
      native.addresses == [
        [
          "a:0"
          "service"
          "web"
        ]
      ]
    && refused unique
    && refused coerced
  );
}
