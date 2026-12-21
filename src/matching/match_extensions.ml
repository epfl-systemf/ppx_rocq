(** Extensions using OCaml's [match] construct. *)

open Ppxlib
open Match_ast

(** {1 Extensions} *)

let rule name key =
  let extension =
    Extension.V3.declare
      name
      Extension.Context.expression
      Ast_pattern.(single_expr_payload Match_syntax.ast_pattern)
      (fun ~ctxt payload ->
        let loc = Expansion_context.Extension.extension_point_loc ctxt in
        match payload with
        | Match_term expr -> Match_term.expand_match ~loc key expr
        | Match_goal expr -> Match_goal.expand_match ~loc key expr)
  in
  Ppxlib.Context_free.Rule.extension extension

let rocq       = rule "rocq" Default
let rocq_lazy  = rule "rocq.lazy" Lazy
let rocq_multi = rule "rocq.multi" Multi
