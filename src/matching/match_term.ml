(** Matching over terms. *)

open Ppxlib
open Match_ast
open Ppx_rocq_quotations

(** {1 Expansion} *)

(** {2 Patterns} *)

let expand_term_pattern ~loc pattern =
  match pattern with
  | Pattern pattern ->
     Quotation.expand Term_quotations.pattern ~loc pattern
  | Wildcard loc ->
     [%expr wildcard]

let expand_match_pattern ~loc = function
  | Match_pattern pattern ->
     let pattern = expand_term_pattern ~loc pattern in
     [%expr match_pattern [%e pattern]]
  | Match_context (pattern, _) ->
     let pattern = expand_term_pattern ~loc pattern in
     [%expr match_context [%e pattern]]

let pattern_variables = function
  | Pattern pattern -> Pattern_variable.find_all pattern
  | Wildcard _      -> Pattern_variable.Set.empty

let match_pattern_variables = function
  | Match_pattern pattern      -> pattern_variables pattern
  | Match_context (pattern, _) -> pattern_variables pattern

let parse_ident_pattern ~loc var =
  let lexbuf = Lexing.from_string var.txt in
  Lexing.set_position lexbuf var.loc.loc_start;
  Lexing.set_filename lexbuf var.loc.loc_start.pos_fname;
  match (Parse.pattern lexbuf).ppat_desc with
  | Ppat_var _ -> Ast_builder.Default.ppat_var ~loc var
  | _          ->
    Ast_builder.Default.ppat_extension ~loc @@
      Location.error_extensionf ~loc
        "This pattern variable is not a valid OCaml identifier"

let expand_pattern_variable (var, n) acc =
  let loc = Pattern_variable.loc var in
  let name = Pattern_variable.ident_name var in
  let name_expr = Ast_builder.Default.estring ~loc name in
  let var = parse_ident_pattern ~loc { txt = name; loc } in
  let value = [%expr Ppx_rocq_runtime.Pattern_matching.get [%e name_expr] __subst] in
  (* Silence "unused variable" warning for non-linear variables. *)
  let allow_unused = n >= 2 in
  if allow_unused then
    [%expr let[@ocaml.warning "-26"] [%p var] = [%e value] in [%e acc]]
  else
    [%expr let [%p var] = [%e value] in [%e acc]]

(** {2 Match cases} *)

let expand_context_variable ~loc = function
  | Match_context (_, Some c) ->
     let loc = Located_string.loc c in
     Ast_builder.Default.ppat_var ~loc (Located_string.to_string_loc c)
  | _ -> [%pat? _]

let expand_case ~loc { lhs; rhs } =
  let pattern = expand_match_pattern ~loc lhs in
  let pattern_vars = match_pattern_variables lhs in
  let context_var = expand_context_variable ~loc lhs in
  match Pattern_variable.Set.elements pattern_vars with
  | [] -> [%expr Ppx_rocq_runtime.Pattern_matching.([%e pattern]), fun [%p context_var] _ -> [%e rhs]]
  | vars ->
     let rhs = List.fold_right expand_pattern_variable vars rhs in
     [%expr Ppx_rocq_runtime.Pattern_matching.([%e pattern]), fun [%p context_var] __subst -> [%e rhs]]

let rec find_unreachable_cases = function
  | [] -> [], []
  | case :: cases ->
     match case.lhs with
     | Match_pattern (Wildcard _) -> [case], cases
     | _ ->
        let reachable, unreachable = find_unreachable_cases cases in
        case :: reachable, unreachable

let term_pattern_loc_start = function
  | Pattern pattern -> (Located_string.loc pattern).loc_start
  | Wildcard loc    -> loc.loc_start

let match_pattern_loc_start = function
  | Match_pattern pattern      -> term_pattern_loc_start pattern
  | Match_context (pattern, _) -> term_pattern_loc_start pattern

let warn_unreachable { lhs; rhs } =
  let loc =
    { loc_start = match_pattern_loc_start lhs;
      loc_end   = rhs.pexp_loc.loc_end;
      loc_ghost = true }
  in
  { txt = "This case is unreachable; consider using match%rocq or match%multi"; loc }

let expand_unreachable_case ~loc case =
  let expr = expand_case ~loc case in
  let { txt = warning; loc } = warn_unreachable case in
  [%expr [%e expr] [@ocaml.ppwarning [%e Ast_builder.Default.estring ~loc warning]]]

let expand_cases key ~loc cases =
  let cases =
    (* Check for unreachable cases in [match%lazy]. *)
    match key with
    | Lazy ->
       let reachable, unreachable = find_unreachable_cases cases in
       (List.map (expand_case ~loc) reachable)
       @ (List.map (expand_unreachable_case ~loc) unreachable)
    | _ ->
       List.map (expand_case ~loc) cases
  in
  Ast_builder.Default.elist ~loc cases

(** {2 Match expressions} *)

let expand_match_key ~loc = function
  | Default -> [%expr Ppx_rocq_runtime.Pattern_matching.match_term]
  | Lazy    -> [%expr Ppx_rocq_runtime.Pattern_matching.lazy_match_term]
  | Multi   -> [%expr Ppx_rocq_runtime.Pattern_matching.multi_match_term]

let expand_match ~loc key { scrutinee; cases } =
  let match_function = expand_match_key ~loc key in
  let cases = expand_cases key ~loc cases in
  match scrutinee with
  | Literal string ->
     let scrutinee = Quotation.expand Term_quotations.constr ~loc string in
     [%expr Proofview.tclBIND [%e scrutinee] (fun __scrutinee -> [%e match_function] __scrutinee [%e cases])]
  | Expression expr ->
     [%expr [%e match_function] [%e expr] [%e cases]]
