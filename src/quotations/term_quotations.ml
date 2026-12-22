(** Quotations that produce and accept terms antiquotations. *)

open Ppxlib
open Template_string

(** {1 Antiquotations} *)

module Antiquotations = struct
  let constr ~loc expr      = [%expr `Constr ([%e expr] : Ppx_rocq_runtime.Terms.constr)]
  let open_constr ~loc expr = [%expr `Open_constr ([%e expr] : Ppx_rocq_runtime.Terms.open_constr)]
  let preterm ~loc expr     = [%expr `Preterm ([%e expr] : Ppx_rocq_runtime.Terms.glob_constr)]
  let expr ~loc expr        = [%expr `Expr ([%e expr] : Ppx_rocq_runtime.Terms.constrexpr)]
  let pattern ~loc expr     = [%expr `Pattern ([%e expr] : Ppx_rocq_runtime.Terms.pattern)]

  let term = [
      ("constr:", constr);
      ("open_constr:", open_constr);
      ("preterm:", preterm);
      ("expr:", expr);
    ]

  let term_or_pattern = ("pattern:", pattern) :: term
end

(** {1 Expansion} *)

let rec runtime_template ~next_id (template: Template_string.t) =
  match template with
  | []                      -> ""
  | Literal lit     :: rest -> Located_string.to_string lit ^ runtime_template ~next_id rest
  | Antiquotation _ :: rest -> "%{" ^ string_of_int next_id ^ "}" ^ runtime_template ~next_id:(next_id + 1) rest

let runtime_template ~loc template =
  let template_string = runtime_template ~next_id:0 template in
  Ast_builder.Default.estring ~loc template_string

let expand_antiquotation ~loc ~implicit ~explicit antiquotation =
  let open Template_string in
  let expr = Antiquotation.expression antiquotation in
  match Antiquotation.kind antiquotation with
  | Implicit      -> implicit ~loc expr
  | Explicit kind ->
     let f = List.assoc (Located_string.to_string kind) explicit in
     f ~loc expr

let expand_fragment ~loc ~implicit ~explicit = function
  | Literal _       -> None
  | Antiquotation a -> Some (expand_antiquotation ~loc ~implicit ~explicit a)

let warn_unknown_antiquotation ~kinds kind =
  let kind_string = Located_string.to_string kind in
  let warning = Format.sprintf "Unknown antiquotation %S" kind_string in
  let hint =
    match Spellcheck.spellcheck kinds kind_string with
    | Some hint -> "\n" ^ hint
    | None      -> ""
  in
  { txt = warning ^ hint; loc = Located_string.loc kind }

let add_warnings warnings expr =
  List.fold_left
    (fun expr { txt; loc } ->
      let warning = Ast_builder.Default.estring ~loc txt in
      [%expr [%e expr] [@ocaml.ppwarning [%e warning]]])
    expr
    warnings

let expand_with_antiquotations ~implicit ~explicit ~parse ~quasiparse ~loc string =
  let kinds = List.map fst explicit in
  let template = Template_string.parse ~kinds string in
  let warnings =
    Template_string.mispelled_antiquotations template
    |> List.map (warn_unknown_antiquotation ~kinds)
  in
  let runtime_template = runtime_template ~loc template |> add_warnings warnings in
  let antiquotations = List.filter_map (expand_fragment ~loc ~implicit ~explicit) template in
  let string_loc = Located_string.loc string in
  let rocq_loc = Quotation.rocq_loc_of_loc string_loc in
  match antiquotations with
  | [] -> parse ~loc ~string_loc ~rocq_loc ~string:runtime_template
  | _  ->
     let antiquotations = Ast_builder.Default.pexp_array ~loc antiquotations in
     quasiparse ~loc ~string_loc ~rocq_loc ~string:runtime_template ~antiquotations

let create ~name ~implicit ~explicit ~parse ~quasiparse =
  let expand ~loc string = expand_with_antiquotations ~implicit ~explicit ~parse ~quasiparse ~loc string in
  Quotation.create ~name ~expand

(** {1 Term quotations} *)

let expr =
  create
    ~name:"expr"
    ~implicit:Antiquotations.expr
    ~explicit:Antiquotations.term
    ~parse:(fun ~loc ~string_loc:_ ~rocq_loc ~string ->
      [%expr Ppx_rocq_runtime.Parsing.parse_constrexpr ~loc:[%e rocq_loc] [%e string]]
      |> Hoister.hoist ~loc ~name:"expr"
    )
    ~quasiparse:(fun ~loc ~string_loc:_ ~rocq_loc ~string ~antiquotations ->
      [%expr Ppx_rocq_runtime.Parsing.constrexpr_of_quasistring ~loc:[%e rocq_loc] [%e string]]
      |> Hoister.hoist ~name:"expr" ~loc
      |> fun t -> [%expr Ppx_rocq_runtime.Parsing.substitute_in_constrexpr [%e t] [%e antiquotations]]
    )

let preterm =
  create
    ~name:"preterm"
    ~implicit:Antiquotations.preterm
    ~explicit:Antiquotations.term
    ~parse:(fun ~loc ~string_loc ~rocq_loc ~string ->
      [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_string ~loc:[%e rocq_loc] [%e string]]
      |> Camltac.persist ~loc ~string_loc
      |> Hoister.hoist ~loc ~name:"preterm"
    )
    ~quasiparse:(fun ~loc ~string_loc ~rocq_loc ~string ~antiquotations ->
      [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_quasistring ~loc:[%e rocq_loc] [%e string]]
      |> Camltac.persist ~loc ~string_loc
      |> Hoister.hoist ~loc ~name:"preterm"
      |> fun t -> [%expr Ppx_rocq_runtime.Parsing.substitute_in_glob_constr [%e t] [%e antiquotations]]
    )

let constr =
  create
    ~name:"constr"
    ~implicit:Antiquotations.constr
    ~explicit:Antiquotations.term
    ~parse:(fun ~loc ~string_loc ~rocq_loc ~string ->
      [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_string ~loc:[%e rocq_loc] [%e string]]
      |> Camltac.persist ~loc ~string_loc
      |> Hoister.hoist ~loc ~name:"preterm"
      |> fun t -> [%expr Ppx_rocq_runtime.Terms.Constr.of_glob_constr [%e t]]
      |> fun t -> [%expr Ppx_rocq_runtime.Tactics.memoize [%e t]]
      |> Hoister.hoist ~loc ~name:"constr"
    )
    ~quasiparse:(fun ~loc ~string_loc ~rocq_loc ~string ~antiquotations ->
      [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_quasistring ~loc:[%e rocq_loc] [%e string]]
      |> Camltac.persist ~loc ~string_loc
      |> Hoister.hoist ~loc ~name:"preterm"
      |> fun t -> [%expr Ppx_rocq_runtime.Parsing.substitute_in_glob_constr [%e t] s]
      |> fun t -> [%expr Ppx_rocq_runtime.Terms.Constr.of_glob_constr [%e t]]
      |> fun body -> [%expr fun s -> [%e body]]
      |> Hoister.hoist ~loc ~name:"constr"
      |> fun f -> [%expr [%e f] [%e antiquotations]]
    )

let open_constr =
  create
    ~name:"open_constr"
    ~implicit:Antiquotations.open_constr
    ~explicit:Antiquotations.term
    ~parse:(fun ~loc ~string_loc ~rocq_loc ~string ->
      [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_string ~loc:[%e rocq_loc] [%e string]]
      |> Camltac.persist ~loc ~string_loc
      |> Hoister.hoist ~loc ~name:"preterm"
      |> fun t -> [%expr Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr [%e t]]
      |> Hoister.hoist ~loc ~name:"open_constr"
    )
    ~quasiparse:(fun ~loc ~string_loc ~rocq_loc ~string ~antiquotations ->
      [%expr Ppx_rocq_runtime.Parsing.glob_constr_of_quasistring ~loc:[%e rocq_loc] [%e string]]
      |> Camltac.persist ~loc ~string_loc
      |> Hoister.hoist ~loc ~name:"preterm"
      |> fun t -> [%expr Ppx_rocq_runtime.Parsing.substitute_in_glob_constr [%e t] s]
      |> fun t -> [%expr Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr [%e t]]
      |> fun body -> [%expr fun s -> [%e body]]
      |> Hoister.hoist ~loc ~name:"open_constr"
      |> fun f -> [%expr [%e f] [%e antiquotations]]
    )

let pattern =
  create
    ~name:"pattern"
    ~implicit:Antiquotations.pattern
    ~explicit:Antiquotations.term_or_pattern
    ~parse:(fun ~loc ~string_loc ~rocq_loc ~string ->
      [%expr Ppx_rocq_runtime.Parsing.glob_pattern_of_string ~loc:[%e rocq_loc] [%e string]]
      |> Camltac.persist ~loc ~string_loc
      |> Hoister.hoist ~loc ~name:"preterm"
      |> fun t -> [%expr Ppx_rocq_runtime.Terms.Pattern.of_glob_constr [%e t]]
      |> Hoister.hoist ~loc ~name:"pattern"
    )
    ~quasiparse:(fun ~loc ~string_loc ~rocq_loc ~string ~antiquotations ->
      [%expr Ppx_rocq_runtime.Parsing.glob_pattern_of_quasistring ~loc:[%e rocq_loc] [%e string]]
      |> Camltac.persist ~loc ~string_loc
      |> Hoister.hoist ~loc ~name:"preterm"
      |> fun t -> [%expr Ppx_rocq_runtime.Parsing.substitute_in_glob_constr [%e t] s]
      |> fun t -> [%expr Ppx_rocq_runtime.Terms.Pattern.of_glob_constr [%e t]]
      |> fun body -> [%expr fun s -> [%e body]]
      |> Hoister.hoist ~loc ~name:"pattern"
      |> fun f -> [%expr [%e f] [%e antiquotations]]
    )
