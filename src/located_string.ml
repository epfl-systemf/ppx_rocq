(** Strings located in OCaml source files. *)

open Ppxlib

(** {1 Located strings} *)

type source =
  { contents : string;
    loc      : location;
    verbatim : bool;
  }

(** A slice inside the original string. *)
type t =
  { source : source; (** Source string. *)
    start  : int;    (** Start of the slice (inclusive). *)
    end_   : int;    (** End of the slice (exclusive). *)
  }

let has_escapes ?delimiter ~loc contents =
  match delimiter with
  | Some _ -> false (* Quoted strings do not accept escape sequences. *)
  | None   ->
     let unescaped_len = String.length contents in
     let escaped_len = loc.loc_end.pos_cnum - loc.loc_start.pos_cnum in
     escaped_len <> unescaped_len

let of_literal ?delimiter ~loc contents =
  let verbatim = not (has_escapes ?delimiter ~loc contents) in
  let source = { contents; loc; verbatim } in
  { source; start = 0; end_ = String.length contents }

let of_ident ~loc contents =
  let source = { contents; loc; verbatim = true } in
  { source; start = 0; end_ = String.length contents }

(** {1 Accessors} *)

let length { source; start; end_ } =
  end_ - start

let to_string { source; start; end_ } =
  String.sub source.contents start (end_ - start)

let advance pos = function
  | '\n' ->
     let cnum = pos.pos_cnum + 1 in
     { pos with
       pos_lnum = pos.pos_lnum + 1;
       pos_bol  = cnum;
       pos_cnum = cnum }
  | _ ->
     { pos with pos_cnum = pos.pos_cnum + 1 }

let loc_verbatim { source; start; end_ } =
  let { loc_start; loc_end } = source.loc in
  let seq = String.to_seq source.contents |> Seq.take end_ in
  let loc_start =
    if start = 0 then loc_start
    else Seq.fold_left advance loc_start (Seq.take start seq)
  in
  let loc_end =
    if end_ = String.length source.contents then loc_end
    else Seq.fold_left advance loc_start (Seq.drop start seq)
  in
  { loc_start; loc_end; loc_ghost = true }

let loc string =
  if string.source.verbatim then loc_verbatim string
  else string.source.loc

let to_string_loc string =
  { txt = to_string string; loc = loc string }

(** {1 Predicates} *)

let is_empty string =
  length string = 0

let starts_with ~prefix string =
  String.starts_with ~prefix (to_string string)

(** {1 Slicing} *)

let clamp ~min ~max x =
  assert (min <= max);
  if x > max then max
  else if x < min then min
  else x

let take n { source; start; end_ } =
  { source; start; end_ = clamp ~min:start ~max:end_ (start + n) }

let drop n { source; start; end_ } =
  { source; start = clamp ~min:start ~max:end_ (start + n); end_ }

let split n { source; start; end_ } =
  if (n < 0 || n > end_ - start) then
    invalid_arg "Located_string.split: invalid split";
  let middle = start + n in
  { source; start; end_ = middle }, { source; start = middle; end_ }

let to_seq { source; start; end_ } =
  String.to_seq source.contents
  |> Seq.take end_
  |> Seq.drop start

let span p string =
  let n =
    to_seq string
    |> Seq.take_while p
    |> Seq.length
  in
  split n string

let to_uchar_seq { source; start; end_ } =
  Seq.unfold (fun i ->
    if i >= end_ then None
    else
      let decode = String.get_utf_8_uchar source.contents i in
      let len    = Uchar.utf_decode_length decode in
      let uchar  = Uchar.utf_decode_uchar decode in
      Some (uchar, i + len))
    start

let span_utf8 p string =
  let n =
    to_uchar_seq string
    |> Seq.take_while p
    |> Seq.map Uchar.utf_8_byte_length
    |> Seq.fold_left (+) 0
  in
  split n string

(** {1 Finding substrings} *)

let start_positions ~f string =
  to_seq string
  |> Seq.mapi (fun i c -> (i, c))
  |> Seq.filter_map (fun (i, c) -> if f c then Some i else None)

let search ~start ~matcher string =
  start_positions ~f:start string
  |> Seq.find_map (fun i ->
         let before, rest = split i string in
         match matcher rest with
         | Some (res, after) -> Some (before, res, after)
         | None              -> None)

let rec search_all ~start ~matcher string =
  match search ~start ~matcher string with
  | Some (_, res, after) -> res :: search_all ~start ~matcher after
  | None                 -> []
