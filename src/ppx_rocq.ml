(** Registration of ppx_rocq extensions. *)

open Ppx_rocq_quotations
open Ppx_rocq_matching

let () =
  Ppxlib.Driver.register_transformation
    ~rules:Quotation.[
      rule String_quotations.ident;
      rule String_quotations.qualid;
      rule String_quotations.vernac;

      rule Term_quotations.expr;
      rule Term_quotations.preterm;
      rule Term_quotations.constr;
      rule Term_quotations.open_constr;
      rule Term_quotations.pattern;

      Match_extensions.rocq;
      Match_extensions.rocq_lazy;
      Match_extensions.rocq_multi;
    ]
    ~impl:(Hoister.expand_hoisting)
    "ppx_rocq"
