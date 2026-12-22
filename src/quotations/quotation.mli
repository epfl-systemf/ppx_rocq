(** Quotations.

    A quotation is a Ppxlib extension [[%rocq.name]] (or [{%rocq.name| …
    |}]) whose payload is a string literal containing Rocq syntax, and
    which is expanded into an OCaml expression. *)

open Ppxlib

(** {1 Quotations} *)

type t
(** Type of quotations. *)

val create : name:string -> expand:(loc:location -> Located_string.t -> expression) -> t
(** [create ~name ~expand] creates a new quotation that expands
    using [expand]. *)

(** {1 Expansion} *)

val rocq_loc_of_loc : location -> expression
(** [rocq_loc_of_loc loc] converts a Ppxlib [location] to an expression
    representing a Rocq [Loc.t]. *)

val expand : t -> loc:location -> Located_string.t -> expression
(** [expand quotation ~loc string] expands [quotation] on [string],
    where [loc] is the location of the whole extension node. *)

val rule : t -> Context_free.Rule.t
(** [rule quotation] creates the Ppxlib expansion rule for [quotation]. *)
