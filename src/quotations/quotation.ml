(** Quotations. *)

open Ppxlib

(** {1 Quotations} *)

type t =
  { expand : (loc:location -> Located_string.t -> expression);
    name   : string }

let create ~name ~expand = { expand; name }

(** {1 Expansion} *)

let rocq_loc_of_loc loc =
  let Location.{ loc_start; loc_end; _ } = loc in
  let file         = Ast_builder.Default.estring ~loc loc_start.pos_fname in
  let line_nb      = Ast_builder.Default.eint ~loc loc_start.pos_lnum in
  let line_nb_last = Ast_builder.Default.eint ~loc loc_end.pos_lnum in
  let bol_pos      = Ast_builder.Default.eint ~loc loc_start.pos_bol in
  let bol_pos_last = Ast_builder.Default.eint ~loc loc_end.pos_bol in
  let bp           = Ast_builder.Default.eint ~loc loc_start.pos_cnum in
  let ep           = Ast_builder.Default.eint ~loc loc_end.pos_cnum in
  [%expr
    Loc.{ fname    = InFile { dirpath = None; file = [%e file] };
      line_nb      = [%e line_nb];
      line_nb_last = [%e line_nb_last];
      bol_pos      = [%e bol_pos];
      bol_pos_last = [%e bol_pos_last];
      bp           = [%e bp];
      ep           = [%e ep];
    }
  ]

let expand quotation ~loc string =
  quotation.expand ~loc string

let located_string =
  let open Ast_pattern in
  pconst_string __ __ __
  |> map ~f:(fun f string loc delimiter -> f (Located_string.of_literal ?delimiter ~loc string))

let extension quotation =
  Extension.V3.declare
    ("rocq." ^ quotation.name)
    Extension.Context.expression
    Ast_pattern.(single_expr_payload (pexp_constant located_string))
    (fun ~ctxt string ->
      let loc = Expansion_context.Extension.extension_point_loc ctxt in
      expand quotation ~loc string)

let rule quotation =
  Context_free.Rule.extension (extension quotation)
