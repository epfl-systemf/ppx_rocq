(** Parsing {!Match_ast.t} from OCaml expressions. *)

open Ppxlib
open Ast_pattern
open Match_ast
open Ppx_rocq_quotations

(** {1 AST patterns}

    Note: some patterns use a unit argument to avoid value
    restriction and recover full parametricity. *)

(** {2 Matching on terms} *)

let literal_string () =
  map
    ~f:(fun f s loc delimiter -> f (Located_string.of_literal ?delimiter ~loc s))
    (pconst_string __ __ __)

let wildcard_pattern () =
  ppat_loc __ ppat_any

let term_pattern () =
  alt
    (map ~f:(fun f lit -> f (Pattern lit)) (ppat_constant (literal_string ())))
    (map ~f:(fun f loc -> f (Wildcard loc)) (wildcard_pattern ()))

let located_ident () =
  map ~f:(fun f label -> f (Located_string.of_ident ~loc:label.loc label.txt)) __'

let match_context_pattern () =
  let context () =
    ppat_construct
      (lident (string "Context"))
      (some (nil ** (term_pattern ())))
  in
  alt
    (map ~f:(fun f pat l -> f (pat, Some l)) (ppat_alias (context ()) (located_ident ())))
    (map ~f:(fun f pat -> f (pat, None)) (context ()))

let match_pattern () =
  alt
    (map ~f:(fun f (pat, id) -> f (Match_context (pat, id))) (match_context_pattern ()))
    (map ~f:(fun f pat -> f (Match_pattern pat)) (term_pattern ()))

let match_case lhs =
  map ~f:(fun f lhs rhs -> f { lhs; rhs })
    (case
       ~lhs
       ~guard:none
       ~rhs:__)

let match_term_case =
  match_case (match_pattern ())

let match_term_cases =
  many match_term_case

let literal_scrutinee =
  let literal_string = pexp_constant (literal_string ()) in
  alt
    literal_string
    (pexp_extension
      (extension (string "constr")
      (single_expr_payload literal_string)))

let match_term_scrutinee =
  alt
    (map ~f:(fun f lit -> f (Literal lit)) literal_scrutinee)
    (map ~f:(fun f exp -> f (Expression exp)) __)

let match_term =
  map ~f:(fun f scrutinee cases -> f { scrutinee; cases })
    (pexp_match match_term_scrutinee match_term_cases)

(** {2 Matching on goals} *)

let hypothesis_name =
  map ~f:(fun f label -> f (Located_string.of_ident ~loc:label.loc label.txt))
    (loc (lident __'))

let hypothesis_body =
  alt
    (map ~f:(fun f pat -> f (pat, None)) (match_pattern ()))
    (map ~f:(fun f binder typ -> f (binder, Some typ))
       (ppat_construct
          (lident (string "::"))
          (some (nil ** (ppat_tuple (match_pattern () ^:: match_pattern () ^:: nil))))))

let hypothesis_pattern =
  map ~f:(fun f name (binder_pattern, type_pattern) -> f { name; binder_pattern; type_pattern })
    (pair hypothesis_name hypothesis_body)

let hypotheses_pattern =
  alt
    (ppat_record (many hypothesis_pattern) closed)
    (map ~f:(fun f -> f []) ppat_any)

let match_goal_case_pattern =
  map ~f:(fun f hypotheses conclusion -> f { hypotheses; conclusion })
    (ppat_tuple (hypotheses_pattern ^:: match_pattern () ^:: nil))

let match_goal_case =
  match_case match_goal_case_pattern

let match_goal_cases =
  many match_goal_case

let match_goal_scrutinee =
  let keyword name = pexp_ident (lident (string name)) in
  let goal         = keyword "goal" in
  let reverse_goal = pexp_apply (keyword "reverse") ((nolabel ** goal) ^:: nil) in
  alt
    (map ~f:(fun f -> f false) goal)
    (map ~f:(fun f -> f true) reverse_goal)

let match_goal =
  map ~f:(fun f reverse cases -> f { reverse; cases })
    (pexp_match match_goal_scrutinee match_goal_cases)

(** {2 General pattern} *)

let ast_pattern =
  alt
    (map ~f:(fun k x -> k (Match_term x)) match_term)
    (map ~f:(fun k x -> k (Match_goal x)) match_goal)
