(** AST traversal with hoisting. *)

open Ppxlib

let hoist ~loc ?name e =
  match name with
  | Some name ->
     let name = Ast_builder.Default.estring ~loc name in
     [%expr [%e e] [@hoist [%e name]]]
  | None -> [%expr [%e e] [@hoist]]

let hoisted_expressions_collector =
  let hoist_attribute = Ast_pattern.(attribute ~name:(string "hoist") ~payload:(alt_option (single_expr_payload (estring __)) (pstr nil))) in
  let expr_pattern = Ast_pattern.(pexp_attributes (hoist_attribute ^:: drop) __) in
  object
    inherit [(pattern * expression) list] Ast_traverse.fold_map as super

    method! expression expr acc =
      let loc = expr.pexp_loc in
      match Ast_pattern.parse_res expr_pattern loc expr (fun prefix unannotated -> (prefix, unannotated)) with
      | Ok (prefix, expr) ->
         let expr, acc = super#expression expr acc in
         let symbol = Ppx_utils.gen_symbol ?prefix () in
         let variable = Ast_builder.Default.pvar ~loc symbol in
         let binding = variable, expr in
         (* The dummy type constraint keeps type errors from mentioning the generated
            name, as OCaml prints "This expression has type…" for non-identifier
            expressions. *)
         let expr = [%expr ([%e Ast_builder.Default.evar ~loc symbol] : _)] in
         (expr, binding :: acc)
      | Error _ ->
         super#expression expr acc
  end

let expand_hoisting structure =
  let loc = Location.none in
  let expand_item item = hoisted_expressions_collector#structure_item item [] in
  let items, bindings =
    List.map expand_item structure
    |> List.split
  in
  let bindings =
    List.flatten bindings
    |> List.rev_map (fun (var, expr) -> [%stri let [%p var] = [%e expr]])
  in
  (* [open (struct … end)] hides our generated bindings from inferred
     signatures, e.g., as printed by [ocamlc -i]. *)
  let bindings_struct =
    match bindings with
    | [] -> []
    | _  -> [%str open [%m Ast_builder.Default.pmod_structure ~loc bindings]]
  in
  bindings_struct @ items
