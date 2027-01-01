{ asserts, circularLookups }:
{
  construct = [ "resolution-inside-a-circular-step" ];
  check = asserts (
    !(builtins.tryEval (builtins.deepSeq circularLookups.moving.imports true)).success
    &&
      circularLookups.stable == {
        imports = [ "m1" ];
        answer = "m1";
      }
    &&
      circularLookups.accumulated == {
        imports = [
          "m1"
          "m2"
        ];
        answer = "m2";
      }
  );
}
