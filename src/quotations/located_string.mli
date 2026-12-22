(** Strings located in OCaml source files. *)

open Ppxlib

(** {1 Located strings}

    We say that a string is {e located} if its value appears in an OCaml
    source file.

    Located strings are stored in their unescaped form, where escape
    sequences have been decoded: the literal ["\n"] takes 2 bytes in
    source (without quotes), but its located string has length 1.
 *)

type t
(** Type of located strings. *)

val of_literal : ?delimiter:string -> loc:location -> string -> t
(** [of_literal ?delimiter ~loc s] represents a located string from the
    unescaped contents [s] of a string literal appearing in source code.

    @param delimiter
      [Some id] for a quoted string [{id|…|id}], and [None] otherwise.

    @param loc
      The location of [s] without its quotes. *)

val of_ident : loc:location -> string -> t
(** [of_ident ~loc id] is the located string for the identifier [id] at
    [loc]. *)

(** {1 Accessors} *)

val length : t -> int
(** [length s] is the length of [s] in bytes. *)

val to_string : t -> string
(** [to_string s] returns the string representation of [s]. *)

val loc : t -> location
(** [loc s] returns a location that contains [s] in source code.

    Depending on the string [s], the location returned may be precisely
    the location of [s] in source, or an approximation. This is due to
    escaped characters and continuation lines, which may prevent us from
    computing a precise location.

    For example, a literal that appears as ["\n"] in source takes up two
    characters, while we only have one in the unescaped version used in
    the OCaml AST.

    Note that [loc s] for [s] a quoted string is always a precise
    location (quoted strings do not allow escape sequences). *)

val to_string_loc : t -> string loc
(** [to_string_loc] returns the Ppxlib located string representation of
    [s]. *)

(** {1 Predicates} *)

val is_empty : t -> bool
(** [is_empty s] is [true] if [length s = 0]. *)

val starts_with : prefix:string -> t -> bool
(** [starts_with ~prefix s] is [true] if the contents of [s] start with
    [prefix]. *)

(** {1 Slicing} *)

val take : int -> t -> t
(** [take n s] is the prefix of [s] of length [n]. *)

val drop : int -> t -> t
(** [drop n s] is [s] without its first [n] characters. *)

val split : int -> t -> t * t
(** [split n s] is [(take n s, drop n s)].

    @raise Invalid_argument if [n < 0] or [n > length s]. *)

val span : (char -> bool) -> t -> t * t
(** [span p s] is [(prefix, rest)], where [prefix] is the longest prefix
    of [s] whose characters all satisfy [p], and [rest] is the remainder
    of the string. *)

val span_utf8 : (Uchar.t -> bool) -> t -> t * t
(** [span_utf8 p s] is like {!span}, except that [p] operates on UTF-8
    characters instead of bytes. [s] is assumed to be valid UTF-8. *)

(** {1 Searching} *)

val search : start:(char -> bool) -> matcher:(t -> ('a * t) option) -> t -> (t * 'a * t) option
(** [search ~start ~matcher s] finds the first match of [matcher] in [s].

    [matcher] is tried at each position where [start] returns [true]. It
    should return [Some (m, rest)] in case of a match, where [m] is the
    parsed value and [rest] is the unconsumed string, or [None]
    otherwise.

    The result is [Some (before, m, after)] for the first successful
    match, where [before] is the part of [s] preceding [m], or [None]
    if there is no match. *)

val search_all : start:(char -> bool) -> matcher:(t -> ('a * t) option) -> t -> 'a list
(** [search_all ~start ~matcher s] finds all matches of [matcher] in
    [s]. *)
