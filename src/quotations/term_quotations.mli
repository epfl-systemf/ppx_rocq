(** Quotations that produce and accept terms antiquotations.

    The payload of these quotations is a Rocq term. It may contain
    antiquotations [%{e}] and [%kind:{e}] that embed OCaml values of
    term-like types into the quoted term. The kinds are [constr:],
    [open_constr:], [preterm:] and [expr:] (and, for {!pattern} only,
    [pattern:]); each expects an OCaml expression of the corresponding
    type. The implicit form [%{e}] uses the kind of the quotation
    itself, e.g., [{%constr| %{e} |}] is [{%constr| %constr:{e} |}]. *)

(** {1 Term quotations} *)

val expr : Quotation.t
(** [{%expr| t |}] is the term [t] as a surface-syntax [constrexpr],
    before any internalization. *)

val preterm : Quotation.t
(** [{%preterm| t |}] is the term [t] as a [glob_constr], that is, after
    internalization but before elaboration. *)

val constr : Quotation.t
(** [{%constr| t |}] is the term [t] elaborated to a closed [constr]. *)

val open_constr : Quotation.t
(** [{%open_constr| t |}] is equivalent to [{%constr| t |}], except that
    holes are allowed. *)

val pattern : Quotation.t
(** [{%pattern| p |}] is the pattern [p], for use in pattern matching on
    terms. *)
