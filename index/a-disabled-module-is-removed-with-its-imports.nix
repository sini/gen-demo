{
  title = "a disabled module is removed with its imports";
  what = "`a-disabled-module-is-removed-with-its-imports`: a path module that imports another and a keyed module, both named in `disabledModules`, are removed with the path module's import on gen-merge and on nixpkgs' own `lib.evalModules`, so a list option reads only the module kept, where gen-merge refused the key by presence; the same modules without `disabledModules` read every value on both engines, the discriminator";
}
