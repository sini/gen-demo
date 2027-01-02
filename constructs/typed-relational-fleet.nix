# ── Typed relational fleet over genRules.typedRelationalProgram ──
#
# Real `gen-schema` kinds (`host` -> `listOf (declarationOf "service")` -> `declarationOf "db"`),
# a rule over two references (`refRelation` + `refRelation`), an exact total with a bound
# (`comparison = { measure = "sum"; op = ">="; bound = 4; }`), one undecided group (`undefined`),
# one withheld pass (`complete = false`), and one unregistered entity refused by name.
{
  genMerge,
  genRules,
  genSelect,
  inputs,
}:
let
  schema = inputs.gen.lib.substrate.schema;

  V = v: { var = v; };
  L = rel: args: {
    inherit rel;
    args = map V args;
  };

  fleetKinds = schema.evalSchema { } [
    {
      config.schema.db.options.env = genMerge.mkOption { type = genMerge.types.str; };
      config.schema.service.options = {
        tier = genMerge.mkOption { type = genMerge.types.str; };
        db = genMerge.mkOption { type = schema.declarationOf "db"; };
      };
      config.schema.host.options = {
        role = genMerge.mkOption { type = genMerge.types.str; };
        services = genMerge.mkOption {
          type = genMerge.types.listOf (schema.declarationOf "service");
          default = [ ];
        };
      };
    }
  ];

  hostKind = fleetKinds.host;
  svcKind = fleetKinds.service;
  dbKind = fleetKinds.db;

  fleetEval = genMerge.evalModuleTree { } [
    {
      options.dbs = schema.mkInstanceRegistry { } dbKind;
      options.services = schema.mkInstanceRegistry {
        refs.db = fleetEval.config.dbs;
      } svcKind;
      options.hosts = schema.mkInstanceRegistry {
        refs.services = fleetEval.config.services;
      } hostKind;
      config.dbs = {
        d0.env = "prod";
        d1.env = "staging";
      };
      config.services = {
        s0 = {
          tier = "prod";
          db = "d0";
        };
        s1 = {
          tier = "staging";
          db = "d1";
        };
      };
      config.hosts = {
        h0 = {
          role = "web";
          services = [ "s0" ];
        };
        h1 = {
          role = "worker";
          services = [ "s1" ];
        };
      };
    }
  ];

  h0Id = fleetEval.config.hosts.h0.id_hash;
  h1Id = fleetEval.config.hosts.h1.id_hash;
  d0Id = fleetEval.config.dbs.d0.id_hash;
  d1Id = fleetEval.config.dbs.d1.id_hash;

  hostToSvcs = genRules.refRelation hostKind "services";
  svcToDb = genRules.refRelation svcKind "db";
  hostRel = genRules.kindRelation hostKind;

  fleetRegs = {
    host = {
      kind = hostKind;
      entries = fleetEval.config.hosts;
    };
    service = {
      kind = svcKind;
      entries = fleetEval.config.services;
    };
    db = {
      kind = dbKind;
      entries = fleetEval.config.dbs;
    };
  };

  # Exact & violated pass: 2-ref rule `host -> (listOf service) -> db` + negated cycle for `riskyA`/`riskyB`
  fleetSolved = genRules.typedRelationalProgram {
    registries = fleetRegs;
    relations = {
      usesDb = [
        "host"
        "db"
      ];
      riskyA = [ "host" ];
      riskyB = [ "host" ];
    };
    rules = [
      {
        name = "two-refs";
        head = L "usesDb" [
          "h"
          "d"
        ];
        pos = [
          (L hostToSvcs [
            "h"
            "s"
          ])
          (L svcToDb [
            "s"
            "d"
          ])
        ];
        selects = [
          {
            var = "h";
            selector = genSelect.kind hostKind;
          }
        ];
      }
      {
        name = "riskyA";
        head = L "riskyA" [ "h" ];
        pos = [ (L hostRel [ "h" ]) ];
        neg = [ (L "riskyB" [ "h" ]) ];
      }
      {
        name = "riskyB";
        head = L "riskyB" [ "h" ];
        pos = [ (L hostRel [ "h" ]) ];
        neg = [ (L "riskyA" [ "h" ]) ];
      }
    ];
    complete = true;
    prior = null;
    aggregate = {
      groups = [
        "exact_violated"
        "undecided"
      ];
      tuples = [
        {
          group = "exact_violated";
          member = "h0";
          rel = "usesDb";
          args = [
            h0Id
            d0Id
          ];
          value = 5;
        }
        {
          group = "exact_violated";
          member = "h1";
          rel = "usesDb";
          args = [
            h1Id
            d1Id
          ];
          value = 2;
        }
        {
          group = "undecided";
          member = "h0";
          rel = "riskyA";
          args = [ h0Id ];
          value = 6;
        }
      ];
      comparison = {
        measure = "sum";
        op = ">=";
        bound = 4;
      };
    };
  };

  # Withheld pass (`complete = false`)
  fleetWithheld = genRules.typedRelationalProgram {
    registries = fleetRegs;
    relations = {
      usesDb = [
        "host"
        "db"
      ];
    };
    rules = [
      {
        name = "two-refs";
        head = L "usesDb" [
          "h"
          "d"
        ];
        pos = [
          (L hostToSvcs [
            "h"
            "s"
          ])
          (L svcToDb [
            "s"
            "d"
          ])
        ];
      }
    ];
    complete = false;
    prior = null;
    aggregate = {
      groups = [ "exact_violated" ];
      tuples = [
        {
          group = "exact_violated";
          member = "h0";
          rel = "usesDb";
          args = [
            h0Id
            d0Id
          ];
          value = 5;
        }
      ];
      comparison = {
        measure = "sum";
        op = ">=";
        bound = 4;
      };
    };
  };

  # Unregistered entity refused by name
  fleetUnregistered = genRules.typedRelationalProgram {
    registries = fleetRegs;
    relations = {
      bad = [ "host" ];
    };
    rules = [
      {
        name = "bad";
        head = L "bad" [ "h" ];
        pos = [
          {
            rel = hostRel;
            args = [ { id = "unregistered-host"; } ];
          }
          (L hostRel [ "h" ])
        ];
      }
    ];
    complete = true;
    prior = null;
  };
in
{
  inherit
    fleetSolved
    fleetWithheld
    fleetUnregistered
    h0Id
    d0Id
    ;
}
