{
  title = "a cross-instance nixpkgs type decides";
  what = "`foreign-type-cross-instance-decides`: through the hub's `modules.types.typeEq`, `port`, `ints.between`, `nonEmptyStr`, `addCheck str` and `listOf port` from two nixpkgs lib instances compare unequal where the record `==` overflowed, and two records sharing every closure still separate on `description`";
}
