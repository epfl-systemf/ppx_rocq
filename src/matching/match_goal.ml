(** Matching over goals. *)

open Ppxlib
open Match_ast
open Ppx_rocq_quotations

(** {1 Expansion} *)

(** {2 Match patterns} *)

(** Binder patterns interpret wildcard _ as matching any hypothesis,
    whether they have a body or not. Hence it is slightly different from
    "_", which matches hypotheses with {e any} body. *)
let expand_binder_pattern ~loc pattern =
  match pattern with
  | Match_pattern (Wildcard _) -> None
  | _                          -> Some (Match_term.expand_match_pattern ~loc pattern)

let expand_type_pattern ~loc pattern =
  match pattern with
  | Some pattern -> Match_term.expand_match_pattern ~loc pattern
  | None         -> [%expr match_pattern wildcard]

let expand_match_goal_hypothesis ~loc { binder_pattern; type_pattern; _ } =
  let typ = expand_type_pattern ~loc type_pattern in
  match expand_binder_pattern ~loc binder_pattern with
  | Some binder -> [%expr hypothesis ~binder:[%e binder] [%e typ]]
  | None        -> [%expr hypothesis [%e typ]]

let expand_match_goal_pattern ~loc { hypotheses; conclusion } =
  let hypotheses = List.map (expand_match_goal_hypothesis ~loc) hypotheses in
  let conclusion = Match_term.expand_match_pattern ~loc conclusion in
  [%expr
    Ppx_rocq_runtime.Pattern_matching.(goal_pattern
      [%e Ast_builder.Default.elist ~loc hypotheses]
      [%e conclusion])]

(** {2 Pattern variables} *)

let hypothesis_pattern_variables { binder_pattern; type_pattern; _ } =
  Pattern_variable.Set.union
    (Match_term.match_pattern_variables binder_pattern)
    (match type_pattern with
     | Some pattern -> Match_term.match_pattern_variables pattern
     | None         -> Pattern_variable.Set.empty)

let hypotheses_pattern_variables hypotheses =
  List.map hypothesis_pattern_variables hypotheses
  |> List.fold_left Pattern_variable.Set.union Pattern_variable.Set.empty

let match_goal_pattern_variables { hypotheses; conclusion } =
  Pattern_variable.Set.union
    (hypotheses_pattern_variables hypotheses)
    (Match_term.match_pattern_variables conclusion)

(** {2 Match cases} *)

let hypothesis_pattern ~loc { name; binder_pattern; type_pattern } =
  let hyp_var =
    Ast_builder.Default.ppat_var
      ~loc:(Located_string.loc name)
      (Located_string.to_string_loc name)
  in
  let binder_context_var = Match_term.expand_context_variable ~loc binder_pattern in
  let type_context_var =
    match type_pattern with
    | Some pattern -> Match_term.expand_context_variable ~loc pattern
    | None         -> [%pat? _]
  in
  [%pat? [%p hyp_var], [%p binder_context_var], [%p type_context_var]]

let bind_hypotheses ~loc hypotheses body =
  match hypotheses with
  | [] -> [%expr fun _ -> [%e body]]
  | _  ->
     let pattern =
       List.map (hypothesis_pattern ~loc) hypotheses
       |> Ast_builder.Default.ppat_array ~loc
     in
     [%expr
       fun __hyps ->
         let[@ocaml.warning "-8"] [%p pattern] = __hyps in
         [%e body]]

let expand_case ~loc { lhs; rhs } =
  let pattern = expand_match_goal_pattern ~loc lhs in
  let pattern_vars = match_goal_pattern_variables lhs in
  let conclusion_context_var = Match_term.expand_context_variable ~loc lhs.conclusion in
  let continuation =
    match Pattern_variable.Set.elements pattern_vars with
    | []   -> [%expr fun [%p conclusion_context_var] _ -> [%e rhs]]
    | vars ->
       let rhs = List.fold_right Match_term.expand_pattern_variable vars rhs in
       [%expr fun [%p conclusion_context_var] __subst -> [%e rhs]]
  in
  [%expr [%e pattern], [%e bind_hypotheses ~loc lhs.hypotheses continuation]]

let expand_cases ~loc cases =
  List.map (expand_case ~loc) cases
  |> Ast_builder.Default.elist ~loc

(** {2 Match expressions} *)

let expand_match_key ~loc = function
  | Default -> [%expr Ppx_rocq_runtime.Pattern_matching.match_goal]
  | Lazy    -> [%expr Ppx_rocq_runtime.Pattern_matching.lazy_match_goal]
  | Multi   -> [%expr Ppx_rocq_runtime.Pattern_matching.multi_match_goal]

let expand_match ~loc key { reverse; cases } =
  let match_function = expand_match_key ~loc key in
  let reverse = Ast_builder.Default.ebool ~loc reverse in
  let cases = expand_cases ~loc cases in
  [%expr [%e match_function] ~reverse:[%e reverse] [%e cases]]
