(** Parsing {!Match_ast.t} from OCaml expressions. *)

open Ppxlib

val ast_pattern : (expression, Match_ast.t -> expression, expression) Ast_pattern.t
(** [ast_pattern] is the AST pattern that parses an expression into a {!Match_ast.t}. *)
