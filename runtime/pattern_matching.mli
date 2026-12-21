(** Support for pattern matching on terms and goals. *)

open Ltac2_plugin
open Tac2match
open Names
open Proofview
open Pattern

(** {1 Matcher DSL} *)

type term_matcher
(** Type of matchers on terms. *)

val wildcard : constr_pattern tactic
(** [wildcard] is the wildcard pattern. *)

val match_pattern : constr_pattern tactic -> term_matcher
(** [match_pattern pattern] constructs a match pattern that matches
    exactly [pattern]. *)

val match_context : constr_pattern tactic -> term_matcher
(** [match_context pattern] matches any subterm that matches
    [pattern]. *)

type hypothesis_matcher
(** Type of matchers on hypotheses. *)

val hypothesis : ?binder:term_matcher -> term_matcher -> hypothesis_matcher
(** [hypothesis ?binder typ] constructs a matcher on hypotheses using
    [binder] and [typ]. *)

type goal_matcher
(** Type of matchers on goals. *)

val goal_pattern : hypothesis_matcher list -> term_matcher -> goal_matcher
(** [goal_pattern hyps conclusion] creates a goal matcher for [hyps] and
    [conclusion]. *)

(** {1 Substitutions} *)

type substitution = Ltac_pretype.patvar_map
(** Type of substitutions. *)

val get : string -> substitution -> Evd.econstr
(** [get x subst] returns the constr that is mapped to [x] in
    [subst]. *)

(** {1 Matching over terms} *)

type 'a case = term_matcher * 'a continuation
(** Type of cases in term matching. *)

and 'a continuation = context -> substitution -> 'a tactic
(** Type of continuations in a pattern matching branch. *)

val match_term : EConstr.constr -> 'a case list -> 'a tactic
(** [match_term t cases] performs pattern matching on term [t] with
    backtracking, i.e., if a branch fails, the next branch is [tried]. *)

val lazy_match_term : EConstr.constr -> 'a case list -> 'a tactic
(** [lazy_match_term t cases] performs pattern matching on term [t], committing
    to the first branch that matches. *)

val multi_match_term : EConstr.constr -> 'a case list -> 'a tactic
(** [multi_match_term t cases] performs pattern matching on term [t] just like
    [match_term t], but additionally if a tactic fails after the [match], the
    next branch is tried. *)

(** {1 Matching over goals} *)

type 'a goal_case = goal_matcher * ((Id.t * context * context) array -> 'a continuation)
(** Type of cases in a goal pattern-matching expression.

    The continuation takes an array of hypotheses with their names,
    binder context, and type contexts, as well as the context for the
    conclusion and the pattern-variable substitution map. *)

val match_goal : ?reverse:bool -> 'a goal_case list -> 'a tactic
(** [match_goal ?reverse cases] performs goal matching on the current
    goal with backtracking, i.e., if a branch tactic fails, the next
    branch is tried. *)

val lazy_match_goal : ?reverse:bool -> 'a goal_case list -> 'a tactic
(** [lazy_match_goal ?reverse cases] performs goal matching on the
    current goal, committing to the first branch that matches. *)

val multi_match_goal : ?reverse:bool -> 'a goal_case list -> 'a tactic
(** [multi_match_goal ?reverse ~cases] performs goal matching on the
    current goal like [match_goal], additionally trying the next branch
    if a tactic fails after the [match]. *)
