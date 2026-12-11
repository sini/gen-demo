{
  title = "twin aspect kinds over one shared mkType are one kind";
  what = "`aspect-twin-kinds-one-mktype`: two `mkAspectSchema` calls over `aspect-cnf.nix` each declare an `aspect` kind over gen-aspects' one shared `mkType`, and `kindEq` admits the pair, where upstream Nix and Determinate refused it naming the sealed `mkType` and Lix admitted it; two `selvage` kinds over one `mkType` are one kind, and over two lambdas of one text are refused";
}
