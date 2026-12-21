(** Rocq identifiers.

    See Rocq's lexical conventions:
    https://rocq-prover.org/doc/V9.0.1/refman/language/core/basic.html#syntax-conventions
 *)

let is_valid_first_letter c =
  let c = Uchar.to_int c in
  Unicode.is_valid_ident_initial (Unicode.classify c)

let is_valid_subsequent_letter c =
  let c = Uchar.to_int c in
  Unicode.is_valid_ident_trailing (Unicode.classify c)

let is_valid_letter c =
  is_valid_first_letter c || is_valid_subsequent_letter c
