(** Pattern variables.

    A pattern variable is an expression of the form [?x] or [@?x] that
    occurs in match patterns. *)

open Ppxlib
open Ppx_rocq_quotations

(** {1 Pattern variables} *)

(** Kind of pattern variables. *)
type kind =
  | First_order  (** [?name] *)
  | Second_order (** [@?name] *)

type t
(** Type of pattern variables. *)

val kind : t -> kind
(** [kind var] returns the kind of [var]. *)

val ident_name : t -> string
(** [ident_name var] returns the name of the identifier of the pattern
    variable. *)

val loc : t -> location
(** [loc var] returns the location of the pattern variable in source
    code. *)

(** {1 Finding pattern variables} *)

(** Multi-sets of pattern variables, keyed by their name. *)
module Set : sig
  type t
  type elt

  val empty : t
  (** [empty] is the empty set of pattern variables. *)

  val add : elt -> t -> t
  (** [add var s] adds an occurrence of the pattern variable to the
      set. *)

  val union : t -> t -> t
  (** [union s1 s2] takes the union of two sets of pattern variables,
      adding the occurrences of each variable. *)

  val elements : t -> (elt * int) list
  (** [elements s] returns the list of elements of [s] along with their
      number of occurrences. *)
end with type elt := t

val find_all : Located_string.t -> Set.t
(** [find_all string] finds all pattern variables in [string]. *)
