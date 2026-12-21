(** Quotations that support string interpolation.

    The payload of these quotations may contain implicit antiquotations
    [%{e}], where [e] is an OCaml expression of type [string] that is
    spliced into the quoted text before it is parsed at runtime. *)

(** {1 String interpolating quotations} *)

val ident : Quotation.t
(** [{%ident| x |}] is the Rocq identifier [x]. *)

val qualid : Quotation.t
(** [{%qualid| x.y |}] is the qualified identifier [x.y]. *)

val vernac : Quotation.t
(** [{%vernac| Command. |}] is the vernacular command [Command.]. *)
