(** Template strings. *)

open Ppxlib

(** {1 Antiquotations} *)

module Antiquotation = struct

  type kind =
    | Implicit                     (** [%{…}] *)
    | Explicit of Located_string.t (** [%kind:{…}] *)

  type t = { kind : kind; expr : expression }

  let kind { kind } = kind
  let expression { expr } = expr

  (** {2 Parsing} *)

  let is_valid_kind_letter = function
    | 'a' .. 'z' | 'A' .. 'Z' | '_' -> true
    | _                             -> false

  let is_valid_kind kind =
    String.ends_with ~suffix:":" kind &&
    String.length kind > 1 && (* kind <> ":" *)
    String.for_all is_valid_kind_letter (String.sub kind 0 (String.length kind - 1))

  let parse_kind ~kinds string =
    assert (List.for_all is_valid_kind kinds);
    let open Located_string in
    let kind, rest = span (Fun.negate (Char.equal '{')) string in
    if is_empty rest then `None
    else
      match to_string kind with
      | ""                      -> `Ok (Implicit, rest)
      | k when List.mem k kinds -> `Ok (Explicit kind, rest)
      | k when is_valid_kind k  -> `Mispelled (kind, rest)
      | _                       -> `None

  let parse_expression expr =
    let loc = Located_string.loc expr in
    let lexbuf = Lexing.from_string (Located_string.to_string expr) in
    Lexing.set_position lexbuf loc.loc_start;
    Lexing.set_filename lexbuf loc.loc_start.pos_fname;
    Parse.expression lexbuf

  let unclosed_antiquotation expr =
    let loc = Located_string.loc expr in
    Ast_builder.Default.pexp_extension ~loc @@
      Location.error_extensionf ~loc
        "Unclosed antiquotation\nHint: close the antiquotation with '}'"

  let start = Char.equal '%'

  let parse ~kinds string =
    let open Located_string in
    let percent, string = split 1 string in
    match parse_kind ~kinds string with
    | `None | `Mispelled _ -> None
    | `Ok (kind, rest)     ->
       let opening_brace, rest = split 1 rest in
       let expr, rest = span (Fun.negate (Char.equal '}')) rest in
       if is_empty rest then
         Some ({ kind; expr = unclosed_antiquotation expr }, rest)
       else
         let rest = drop 1 rest in (* Skip '}' *)
         Some ({ kind; expr = parse_expression expr }, rest)
end

(** {1 Template strings} *)

type fragment =
  | Literal of Located_string.t
  | Antiquotation of Antiquotation.t

type t = fragment list

let constant_template literal =
  if Located_string.is_empty literal then []
  else [Literal literal]

let rec parse ~kinds string =
  let matcher = Antiquotation.parse ~kinds in
  match Located_string.search ~start:Antiquotation.start ~matcher string with
  | Some (before, antiquotation, after)  ->
     constant_template before @ [Antiquotation antiquotation] @ parse ~kinds after
  | None ->
     constant_template string

(** {1 Mispelled antiquotations} *)

let mispelled_matcher string =
  let percent, string = Located_string.split 1 string in
  match Antiquotation.parse_kind ~kinds:[] string with
  | `Ok _        -> assert false (* kinds is empty *)
  | `Mispelled m -> Some m
  | `None        -> None

let fragment_mispelled_antiquotations = function
  | Antiquotation _ -> []
  | Literal literal ->
     Located_string.search_all
       ~start:Antiquotation.start
       ~matcher:mispelled_matcher literal

let rec mispelled_antiquotations template =
  List.concat_map fragment_mispelled_antiquotations template
