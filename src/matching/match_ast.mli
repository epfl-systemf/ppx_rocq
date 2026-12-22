(** Match expression AST. *)

open Ppxlib
open Ppx_rocq_quotations

(** {1 Match expressions} *)

(** Type of pattern-matching variants. *)
type match_key =
  | Default (** Default backtracking pattern-matching. *)
  | Lazy    (** Non-backtracking. *)
  | Multi   (** Backtracking even after the match. *)

(** Type of match expressions. *)
type t =
  | Match_term of match_term
  | Match_goal of match_goal

(** {1 Matching on terms} *)

(** Type of pattern-matching expressions on terms. *)
and match_term =
  { scrutinee : match_term_scrutinee; (** Scrutinee of the [match] expression. *)
    cases     : match_term_cases;     (** Cases of the [match]. *)
  }

(** Type of scrutinees in a pattern-matching expression on terms. *)
and match_term_scrutinee =
  | Literal of Located_string.t (** e.g. ["1"] or [{%constr| 1 |}]. *)
  | Expression of expression    (** e.g. [x] *)

and match_term_cases = match_term_case list

(** Type of match cases in a pattern-matching expression on terms. *)
and match_term_case = match_pattern match_case

(** Type of match cases. *)
and 'a match_case =
  { lhs : 'a;
    rhs : expression }

(** Type of match patterns on terms. *)
and match_pattern =
  | Match_pattern of term_pattern                           (** Matches the whole term. *)
  | Match_context of term_pattern * Located_string.t option (** e.g. [Context "?x + ?y" as c] *)

(** Type of match patterns on terms. *)
and term_pattern =
  | Pattern of Located_string.t (** e.g. ["?x + ?y"] *)
  | Wildcard of location        (** [_] *)

(** {1 Matching on goals} *)

and match_goal =
  { reverse : bool;            (** Whether the order in which hypotheses are matched on should be reversed. *)
    cases   : match_goal_cases (** Cases of the pattern matching expression. *)
  }

and match_goal_cases = match_goal_case list

(** Type of cases in pattern-matching expressions on goals. *)
and match_goal_case = match_goal_pattern match_case

(** Type of patterns on goals. *)
and match_goal_pattern =
  { hypotheses : hypothesis_pattern list;
    conclusion : match_pattern }

(** Type of patterns for matching hypotheses. *)
and hypothesis_pattern =
  { name           : Located_string.t;     (** Name of the hypothesis. *)
    binder_pattern : match_pattern;        (** Pattern to apply to the binder. *)
    type_pattern   : match_pattern option; (** Pattern to apply to the type. *)
  }
