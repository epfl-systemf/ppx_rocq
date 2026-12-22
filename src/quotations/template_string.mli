(** Template strings.

    A template string is a string in which OCaml expressions can be
    embedded using {e antiquotations}. For example, the template

    {[forall x, %{t} = %constr:{f x}]}

    consists of the literal ["forall x, "], an implicit antiquotation
    of [t], the literal [" = "], and an antiquotation of [f x] with
    kind [constr:]. *)

open Ppxlib

(** {1 Antiquotations} *)

module Antiquotation : sig

  (** The kind of an antiquotation. *)
  type kind =
    | Implicit (** [%{…}]. *)
    | Explicit of Located_string.t (** [%kind{…}]. *)

  type t
  (** Type of antiquotations. *)

  val kind : t -> kind
  (** [kind antiquotation] returns the kind of [antiquotation]. *)

  val expression : t -> expression
  (** [expression antiquotation] returns the OCaml expression between
      the braces of [antiquotation]. *)
end

(** {1 Template strings} *)

(** Type of template strings. *)
type t = fragment list
and fragment =
  | Literal of Located_string.t
  | Antiquotation of Antiquotation.t

(** {1 Parsing} *)

val parse : kinds:string list -> Located_string.t -> t
(** [parse ~kinds s] parses [s] into a template string.

    An antiquotation is either [%{expr}], or [%kind{expr}] where [kind]
    is an element of [kinds]. For example, with [~kinds:["constr:"]]:

    - [%{x}] is an implicit antiquotation;
    - [%constr:{x}] is an antiquotation of kind ["constr:"];
    - [%constr{x}] and [%foo:{x}] are not antiquotations, and are kept
      as literal text.

    [expr] extends up to the first ['}'] and is parsed as an OCaml
    expression. Currently, braces do not nest, so [expr] cannot contain
    [}], nor is it possible to escape a literal [%{]. *)

(** {1 Spell-checking antiquotations} *)

val mispelled_antiquotations : t -> Located_string.t list
(** [mispelled_antiquotations template] returns the list of strings in
    the template that have potentially mispelled antiquotation kinds.

    This method is used to report typos as warnings to the user, e.g.,
    [%constrr:{x}] instead of [%constr:{x}]. *)
