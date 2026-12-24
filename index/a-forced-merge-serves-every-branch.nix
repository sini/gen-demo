{
  title = "a priority over a config-level merge applies to each branch";
  what = "one module's `config` is `mkForce` over a `mkMerge` of two definition sets, each defining a list and an open record, beside a plain definition of the list; an `mkOverride 73` merge of two records sits beside a losing `mkDefault` whose payload throws. Each branch is its own definition at the wrapper's priority, as nixpkgs serves the same modules: the list holds both forced entries in branch order, the record both keys, and the 73 pair is two winning definitions in its own file";
}
