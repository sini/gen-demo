{
  title = "a redeclared union keeps the member's check";
  what = "An option declared twice in nixpkgs, once with a checked list member and once with an already joined union, refuses [ 7 ] and [ 9 ] and serves [ 8 ].";
}
