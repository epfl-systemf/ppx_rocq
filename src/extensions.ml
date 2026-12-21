(** Extension nodes for quoting Rocq terms. *)

open Quotation

let () =
  Ppxlib.Driver.register_transformation
    ~rules:[
      rule String_quotations.ident;
      rule String_quotations.qualid;
      rule String_quotations.vernac;

      rule Term_quotations.expr;
      rule Term_quotations.preterm;
      rule Term_quotations.constr;
      rule Term_quotations.open_constr;
      rule Term_quotations.pattern;

      Match_extensions.Rocq.rule;
      Match_extensions.Lazy.rule;
      Match_extensions.Multi.rule;
    ]
    ~impl:(Hoister.expand_hoisting)
    "ppx_rocq"
