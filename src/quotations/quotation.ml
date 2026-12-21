(** Quotations. *)

open Ppxlib

(** {1 Quotations} *)

type t =
  { expand : (loc:location -> Located_string.t -> expression);
    name   : string }

let create ~name ~expand = { expand; name }

(** {1 Expansion} *)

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
