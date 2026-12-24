{
  title = "a node's own differing copies each arrive";
  what = "`differing-own-copies-each-arrive`: `bolt` writes two copies of one named value that differ, `twill 9007199254740993` and `twill 9007199254740992`; `skein` writes `twill 9007199254740992.0`, which `==` holds equal to both, so the three are one id. `bolt` still receives both copies, as it does with `skein` absent: its `elementIds` give the id first and `{ id; copy = 1; }` after it, and `skein` receives one";
}
