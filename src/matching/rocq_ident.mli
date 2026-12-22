(** Rocq identifiers.

    This module follows the lexical conventions of the Rocq version
    installed on your machine.
 *)

val is_valid_letter : Uchar.t -> bool
(** [is_valid_letter c] returns [true] if [c] can be used as part of an
    identifier. *)
