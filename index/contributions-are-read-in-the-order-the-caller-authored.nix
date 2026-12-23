{
  title = "contributions are read in the order the caller authored";
  what = "`contributions-are-read-in-the-order-the-caller-authored`: gen-graph's `orderedContributions` over an explicit accessor record (a node list, a comparator, closures; no scope graph): `weft`'s pull of its peer `warp` reads warp's exposed children in the comparator's order (`warp/indigo` before `warp/ecru`), keeping both authored `linen` threads; `loom` receives `warp/indigo`'s push through its source transform and `warp/indigo` has fired; `warp/ecru`, inheriting and unbound, reads `warp`'s fault; a node listed twice is refused, catchably";
}
