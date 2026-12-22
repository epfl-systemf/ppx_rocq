(** Pattern variables. *)

open Ppxlib
open Ppx_rocq_quotations

(** {1 Pattern variables} *)

type kind =
  | First_order
  | Second_order

type t =
  { name: Located_string.t;
    kind: kind }

let kind { kind } = kind

let ident_name { name; kind } =
  let n =
    match kind with
    | First_order  -> 1
    | Second_order -> 2
  in
  Located_string.drop n name |> Located_string.to_string

let loc { name } = Located_string.loc name

(** {2 Sets} *)

module Ord = struct
  type nonrec t = t
  let compare x y = String.compare (ident_name x) (ident_name y)
end

module Map = Map.Make(Ord)

module Set = struct
  type t = int Map.t

  let empty = Map.empty

  let add elt s =
    Map.update elt (function Some n -> Some (n + 1) | None -> Some 1) s

  let union s1 s2 =
    Map.merge (fun _ v1 v2 ->
        match v1, v2 with
        | Some n, Some m -> Some (n + m)
        | Some n, None   -> Some n
        | None  , Some m -> Some m
        | None  , None   -> None
      ) s1 s2

   let elements = Map.bindings

   let of_list l = List.fold_right add l empty
end

(** {2 Parsing} *)

let variable_kind (string: Located_string.t) =
  if Located_string.starts_with ~prefix:"@?" string then
    let prefix, rest = Located_string.split 2 string in
    Some (Second_order, prefix, rest)
  else if Located_string.starts_with ~prefix:"?" string then
    let prefix, rest = Located_string.split 1 string in
    Some (First_order, prefix, rest)
  else
    None

let variable_matcher (string: Located_string.t) =
  match variable_kind string with
  | None -> None
  | Some (kind, prefix, rest) ->
     let open Located_string in
     let name, rest = span_utf8 Rocq_ident.is_valid_letter rest in
     if is_empty name then None
     else
       (* Include the "@?" or "?" in the name. *)
       Some ({ name = take (length prefix + length name) string; kind }, rest)

let rec find_all string =
  let variables =
    Located_string.search_all
      ~start:(fun c -> c == '?' || c == '@')
      ~matcher:variable_matcher
      string
  in Set.of_list variables
