# One requirer (`loom/shuttle`), one provider (`mill/spindle`) and one hole between them. The hole is refined: a
# count of threads, 8 or more. The provider writes the count it offers as `threadCount.value`.
{
  genAspects,
  genLink,
  genMerge,
  genSchema,
}:
let
  keySemantics.threadCount = {
    category = "facet";
    contract = "refined";
    option = genMerge.mkOption {
      type = with genMerge.types; nullOr (either (lazyAttrsOf raw) raw);
      default = null;
    };
    refinedType = genSchema.refined genMerge.types.int {
      check = count: count >= 8;
      message = "the shuttle needs 8 threads or more";
    };
  };
  aspectSchema = genAspects.mkAspectSchema { inherit keySemantics; };
  source = origin: aspects: {
    inherit keySemantics;
    origin = [ origin ];
    registry =
      (genMerge.evalModuleTree { } [
        { options.schema = aspectSchema.schemaOption; }
        (aspectSchema.mkAspectModule { })
        { config = { inherit aspects; }; }
      ]).config.aspects;
  };
in
{
  # The federation for one provider body; read any field of it to have the hole judged.
  threadedBy =
    spindle:
    genLink.link { edges."loom/shuttle".threadCount = "mill/spindle"; } [
      (source "mill" { inherit spindle; })
      (source "loom" { shuttle.threadCount.requires = [ ]; })
    ];
}
