{
  title = "a wrapped value declared twice keeps its check";
  what = "`wrapped-check-redeclared`: `spool` declared twice with one nixpkgs `addCheck` over gen-merge's `int` refuses `5` and reads `2`, where gen-merge merged to bare `int` and served `5`; declared beside plain `int`, in either order, the merge is met: it reads `2` and refuses `5`, which the added check rejects, by name in `refusals` row 129";
}
