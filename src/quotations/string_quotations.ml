(** Quotations that support string interpolation. *)

open Ppxlib
open Template_string

(** {1 String interpolation}

    Extensions such as [[%ident]] or [[%qualid]] support a limited form
    of templating in the form of string interpolation. *)

let expand_fragment = function
  | Literal lit ->
     let loc = Located_string.loc lit in
     Ast_builder.Default.estring ~loc (Located_string.to_string lit)
  | Antiquotation antiquotation ->
     Antiquotation.expression antiquotation

let expand_template ~loc template =
  let fragments = List.map expand_fragment template in
  match fragments with
  | []         -> [%expr ""]
  | [fragment] -> fragment
  | _          -> [%expr String.concat "" [%e Ast_builder.Default.elist ~loc fragments]]

let warn_disallowed_antiquotation kind =
  let warning = Format.sprintf "Unknown antiquotation %S" (Located_string.to_string kind) in
  { txt = warning; loc = Located_string.loc kind }

let add_warnings warnings expr =
  List.fold_left
    (fun expr { txt; loc } ->
      let warning = Ast_builder.Default.estring ~loc txt in
      [%expr [%e expr] [@ocaml.ppwarning [%e warning]]])
    expr
    warnings

let expand_string_interpolation ~parser ~loc string =
  let template = Template_string.parse ~kinds:[] string in
  let mispellings = Template_string.mispelled_antiquotations template in
  let warnings = List.map warn_disallowed_antiquotation mispellings in
  let template_expr = expand_template ~loc template in
  let rocq_loc = Quotation.rocq_loc_of_loc (Located_string.loc string) in
  let expr = [%expr [%e parser ~loc] ~loc:[%e rocq_loc] [%e template_expr]] in
  add_warnings warnings expr

let create_interpolating ~name ~parser =
  let expand ~loc string = expand_string_interpolation ~parser ~loc string in
  Quotation.create ~name ~expand

(** {1 String interpolating quotations} *)

let ident =
  create_interpolating
    ~name:"ident"
    ~parser:(fun ~loc -> [%expr Ppx_rocq_runtime.Parsing.parse_ident])

let qualid =
  create_interpolating
    ~name:"qualid"
    ~parser:(fun ~loc -> [%expr Ppx_rocq_runtime.Parsing.parse_qualid])

let vernac =
  create_interpolating
    ~name:"vernac"
    ~parser:(fun ~loc -> [%expr Ppx_rocq_runtime.Parsing.parse_vernac])
