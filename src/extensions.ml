(** Extension nodes for quoting Rocq terms. *)

open Ppxlib

(** {1 Extension payloads} *)

(** Payload of an extension consisting of a single string literal. *)
let located_string =
  let open Ast_pattern in
  pconst_string __ __ __
  |> map ~f:(fun f string loc delimiter -> f (Located_string.of_literal ?delimiter ~loc string))

let string_payload =
  Ast_pattern.(single_expr_payload (pexp_constant located_string))

(** {1 Extensions with string interpolation} *)

(** Extensions [[%ident]], [[%qualid]], [[%vernac]] support a limited subset of
    antiquotations in the form of string interpolation. *)

let expand_fragment = function
  | Template_string.Literal lit ->
     let loc = Located_string.loc lit in
     Ast_builder.Default.estring ~loc (Located_string.to_string lit)
  | Template_string.Antiquotation antiquotation ->
     Template_string.Antiquotation.expression antiquotation

let expand_template ~loc template =
  let fragments = List.map expand_fragment template in
  match fragments with
  | []         -> [%expr ""]
  | [fragment] -> fragment
  | _          -> [%expr String.concat "" [%e Ast_builder.Default.elist ~loc fragments]]

let warn_disallowed_antiquotation kind =
  let warning = Format.sprintf "Unknown antiquotation %S" (Located_string.to_string kind) in
  { txt = warning; loc = Located_string.loc kind }

let expand_string_interpolation ~ctxt interpolator string =
  let loc = Expansion_context.Extension.extension_point_loc ctxt in
  let template = Template_string.parse ~kinds:[] string in
  let warnings =
    Template_string.mispelled_antiquotations template
    |> List.map warn_disallowed_antiquotation
  in
  let string_expr = expand_template ~loc template in
  let rocq_loc = Ppx_utils.rocq_loc_of_loc (Located_string.loc string) in
  Ast_diagnostics.warn'
    warnings
    [%expr [%e interpolator] ~loc:[%e rocq_loc] [%e string_expr]]

module Ident = struct
  let expand ~ctxt =
    let loc = Expansion_context.Extension.extension_point_loc ctxt in
    expand_string_interpolation ~ctxt [%expr Ppx_rocq_runtime.Parsing.parse_ident]

  let extension =
    Extension.V3.declare
      "rocq.ident"
      Extension.Context.expression
      string_payload
      expand

  let rule = Ppxlib.Context_free.Rule.extension extension
end

module Qualid = struct
  let expand ~ctxt =
    let loc = Expansion_context.Extension.extension_point_loc ctxt in
    expand_string_interpolation ~ctxt [%expr Ppx_rocq_runtime.Parsing.parse_qualid]

  let extension =
    Extension.V3.declare
      "rocq.qualid"
      Extension.Context.expression
      string_payload
      expand

  let rule = Ppxlib.Context_free.Rule.extension extension
end

module Vernac = struct
  let expand ~ctxt =
    let loc = Expansion_context.Extension.extension_point_loc ctxt in
    expand_string_interpolation ~ctxt [%expr Ppx_rocq_runtime.Parsing.parse_vernac]

  let extension =
    Extension.V3.declare
      "rocq.vernac"
      Extension.Context.expression
      string_payload
      expand

  let rule = Ppxlib.Context_free.Rule.extension extension
end

(** {1 Extensions with antiquotations} *)

(** Extensions [[%expr]], [[%glob_constr]], and [[%constr]] support term
    antiquotations. *)

module Antiquotations = struct
  let constr ~loc expr = [%expr `Constr ([%e expr] : Ppx_rocq_runtime.Terms.constr)]
  let open_constr ~loc expr = [%expr `Open_constr ([%e expr] : Ppx_rocq_runtime.Terms.open_constr)]
  let preterm ~loc expr = [%expr `Preterm ([%e expr] : Ppx_rocq_runtime.Terms.glob_constr)]
  let expr ~loc expr = [%expr `Expr ([%e expr] : Ppx_rocq_runtime.Terms.constrexpr)]
  let pattern ~loc expr = [%expr `Pattern ([%e expr] : Ppx_rocq_runtime.Terms.pattern)]

  let term = [
      ("constr:", constr);
      ("open_constr:", open_constr);
      ("preterm:", preterm);
      ("expr:", expr);
    ]

  let term_or_pattern = ("pattern:", pattern) :: term
end

let runtime_template ~loc template =
  let open Template_string in
  let rec runtime_template ~next_id = function
    | [] -> ""
    | Literal lit :: rest ->
       Located_string.to_string lit ^ runtime_template ~next_id rest
    | Antiquotation _ :: rest ->
       "%{" ^ string_of_int next_id ^ "}" ^ runtime_template ~next_id:(next_id + 1) rest
  in
  Ast_builder.Default.estring ~loc (runtime_template ~next_id:0 template)

let expand_antiquotation ~loc ~default ~explicit antiquotation =
  let open Template_string in
  let expr = Antiquotation.expression antiquotation in
  match Antiquotation.kind antiquotation with
  | Implicit      -> default ~loc expr
  | Explicit kind ->
     let f = List.assoc (Located_string.to_string kind) explicit in
     f ~loc expr

let expand_term_fragment ~loc ~default ~explicit =
  let open Template_string in
  function
  | Literal _       -> None
  | Antiquotation a -> Some (expand_antiquotation ~loc ~default ~explicit a)

let warn_unknown_antiquotation ~kinds kind =
  let kind_string = Located_string.to_string kind in
  let warning = Format.sprintf "Unknown antiquotation %S" kind_string in
  let hint =
    match Spellcheck.spellcheck kinds kind_string with
    | Some hint -> "\n" ^ hint
    | None      -> ""
  in
  { txt = warning ^ hint; loc = Located_string.loc kind }

let expand_with_antiquotations ~default_kind ~allowed_kinds ~parse ~quasiparse ~ctxt string =
  let loc = Expansion_context.Extension.extension_point_loc ctxt in
  let string_loc = Located_string.loc string in
  let kinds = List.map fst allowed_kinds in
  let template = Template_string.parse ~kinds string in
  let warnings =
    Template_string.mispelled_antiquotations template
    |> List.map (warn_unknown_antiquotation ~kinds)
  in
  let runtime_template = runtime_template ~loc template |> Ast_diagnostics.warn' warnings in
  let antiquotations =
    List.filter_map
      (expand_term_fragment ~loc ~default:default_kind ~explicit:allowed_kinds)
      template
  in
  let rocq_loc = Ppx_utils.rocq_loc_of_loc string_loc in
  match antiquotations with
  | [] -> parse ~loc ~string_loc ~rocq_loc ~string:runtime_template
  | _  ->
     let antiquotations = Ast_builder.Default.pexp_array ~loc antiquotations in
     quasiparse ~loc ~string_loc ~rocq_loc ~string:runtime_template ~antiquotations

(** {2 [Constrexpr.constr_expr]} *)

module Expr = struct
  let expand =
    expand_with_antiquotations
      ~default_kind:Antiquotations.expr
      ~allowed_kinds:Antiquotations.term
      ~parse:(fun ~loc ~string_loc:_ ~rocq_loc ~string ->
        [%expr Ppx_rocq_runtime.Parsing.parse_constrexpr ~loc:[%e rocq_loc] [%e string]]
        |> Hoister.hoist ~loc ~name:"expr"
      )
      ~quasiparse:(fun ~loc ~string_loc:_ ~rocq_loc ~string ~antiquotations ->
        [%expr Ppx_rocq_runtime.Parsing.constrexpr_of_quasistring ~loc:[%e rocq_loc] [%e string]]
        |> Hoister.hoist ~name:"expr" ~loc
        |> fun t -> [%expr Ppx_rocq_runtime.Parsing.substitute_in_constrexpr [%e t] [%e antiquotations]]
      )

  let extension =
    Extension.V3.declare
      "rocq.expr"
      Extension.Context.expression
      string_payload
      expand

  let rule = Ppxlib.Context_free.Rule.extension extension
end

(** {2 [Glob_term.glob_constr]} *)

module Preterm = struct
  let expand =
    expand_with_antiquotations
      ~default_kind:Antiquotations.preterm
      ~allowed_kinds:Antiquotations.term
      ~parse:(fun ~loc ~string_loc ~rocq_loc ~string ->
        [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_string ~loc:[%e rocq_loc] [%e string]]
        |> Persistent_objects.persist ~loc ~string_loc
        |> Hoister.hoist ~loc ~name:"preterm"
      )
      ~quasiparse:(fun ~loc ~string_loc ~rocq_loc ~string ~antiquotations ->
        [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_quasistring ~loc:[%e rocq_loc] [%e string]]
        |> Persistent_objects.persist ~loc ~string_loc
        |> Hoister.hoist ~loc ~name:"preterm"
        |> fun t -> [%expr Ppx_rocq_runtime.Parsing.substitute_in_glob_constr [%e t] [%e antiquotations]]
      )

  let extension =
    Extension.V3.declare
      "rocq.preterm"
      Extension.Context.expression
      string_payload
      expand

  let rule = Ppxlib.Context_free.Rule.extension extension
end

(** {2 [EConstr.constr] and [EConstr.t]} *)

module Constr = struct
  let expand =
    expand_with_antiquotations
      ~default_kind:Antiquotations.constr
      ~allowed_kinds:Antiquotations.term
      ~parse:(fun ~loc ~string_loc ~rocq_loc ~string ->
        [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_string ~loc:[%e rocq_loc] [%e string]]
        |> Persistent_objects.persist ~loc ~string_loc
        |> Hoister.hoist ~loc ~name:"preterm"
        |> fun t -> [%expr Ppx_rocq_runtime.Terms.Constr.of_glob_constr [%e t]]
        |> fun t -> [%expr Ppx_rocq_runtime.Tactics.memoize [%e t]]
        |> Hoister.hoist ~loc ~name:"constr"
      )
      ~quasiparse:(fun ~loc ~string_loc ~rocq_loc ~string ~antiquotations ->
        [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_quasistring ~loc:[%e rocq_loc] [%e string]]
        |> Persistent_objects.persist ~loc ~string_loc
        |> Hoister.hoist ~loc ~name:"preterm"
        |> fun t -> [%expr Ppx_rocq_runtime.Parsing.substitute_in_glob_constr [%e t] s]
        |> fun t -> [%expr Ppx_rocq_runtime.Terms.Constr.of_glob_constr [%e t]]
        |> fun body -> [%expr fun s -> [%e body]]
        |> Hoister.hoist ~loc ~name:"constr"
        |> fun f -> [%expr [%e f] [%e antiquotations]]
      )

  let extension =
    Extension.V3.declare
      "rocq.constr"
      Extension.Context.expression
      string_payload
      expand

  let rule = Ppxlib.Context_free.Rule.extension extension
end

module Open_constr = struct
  let expand =
    expand_with_antiquotations
      ~default_kind:Antiquotations.open_constr
      ~allowed_kinds:Antiquotations.term
      ~parse:(fun ~loc ~string_loc ~rocq_loc ~string ->
        [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_string ~loc:[%e rocq_loc] [%e string]]
        |> Persistent_objects.persist ~loc ~string_loc
        |> Hoister.hoist ~loc ~name:"preterm"
        |> fun t -> [%expr Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr [%e t]]
        |> Hoister.hoist ~loc ~name:"open_constr"
      )
      ~quasiparse:(fun ~loc ~string_loc ~rocq_loc ~string ~antiquotations ->
        [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_quasistring ~loc:[%e rocq_loc] [%e string]]
        |> Persistent_objects.persist ~loc ~string_loc
        |> Hoister.hoist ~loc ~name:"preterm"
        |> fun t -> [%expr Ppx_rocq_runtime.Parsing.substitute_in_glob_constr [%e t] s]
        |> fun t -> [%expr Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr [%e t]]
        |> fun body -> [%expr fun s -> [%e body]]
        |> Hoister.hoist ~loc ~name:"open_constr"
        |> fun f -> [%expr [%e f] [%e antiquotations]]
      )

  let extension =
    Extension.V3.declare
      "rocq.open_constr"
      Extension.Context.expression
      string_payload
      expand

  let rule = Ppxlib.Context_free.Rule.extension extension
end

(** {2 [Pattern.constr_pattern]} *)

module Pattern = struct
  let expand =
    expand_with_antiquotations
      ~default_kind:Antiquotations.pattern
      ~allowed_kinds:Antiquotations.term_or_pattern
      ~parse:(fun ~loc ~string_loc ~rocq_loc ~string ->
        [%expr Ppx_rocq_runtime.Parsing.glob_pattern_of_string ~loc:[%e rocq_loc] [%e string]]
        |> Persistent_objects.persist ~loc ~string_loc
        |> Hoister.hoist ~loc ~name:"preterm"
        |> fun t -> [%expr Ppx_rocq_runtime.Terms.Pattern.of_glob_constr [%e t]]
        |> Hoister.hoist ~loc ~name:"pattern"
      )
      ~quasiparse:(fun ~loc ~string_loc ~rocq_loc ~string ~antiquotations ->
        [%expr Ppx_rocq_runtime.Parsing.glob_pattern_of_quasistring ~loc:[%e rocq_loc] [%e string]]
        |> Persistent_objects.persist ~loc ~string_loc
        |> Hoister.hoist ~loc ~name:"preterm"
        |> fun t -> [%expr Ppx_rocq_runtime.Parsing.substitute_in_glob_constr [%e t] s]
        |> fun t -> [%expr Ppx_rocq_runtime.Terms.Pattern.of_glob_constr [%e t]]
        |> fun body -> [%expr fun s -> [%e body]]
        |> Hoister.hoist ~loc ~name:"pattern"
        |> fun f -> [%expr [%e f] [%e antiquotations]]
      )

  let extension =
    Extension.V3.declare
      "rocq.pattern"
      Extension.Context.expression
      string_payload
      expand

  let rule = Ppxlib.Context_free.Rule.extension extension
end

(**/**)

let () =
  Ppxlib.Driver.register_transformation
    ~rules:[
      Ident.rule;
      Qualid.rule;
      Vernac.rule;

      Expr.rule;
      Preterm.rule;
      Constr.rule;
      Open_constr.rule;
      Pattern.rule;

      Match_extensions.Rocq.rule;
      Match_extensions.Lazy.rule;
      Match_extensions.Multi.rule;
    ]
    ~impl:(Hoister.expand_hoisting)
    "ppx_rocq"
