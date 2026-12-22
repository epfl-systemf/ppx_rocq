(** API for parsing terms. *)

let parse ?loc entry s = Procq.parse_string ?loc entry s

(** Execute function [f] in synterp phase. This function is a hack that tricks
    Rocq by temporarily setting the [Flags.in_synterp] flag. *)

[%%if rocq < (9, 2)]
let with_synterp f =
  let old = !Flags.in_synterp_phase in
  Flags.in_synterp_phase := true;
  Fun.protect
    ~finally:(fun () -> Flags.in_synterp_phase := old)
    f
[%%else]
let with_synterp f =
  let old = !Flags.in_synterp_phase in
  Flags.in_synterp_phase := Some true;
  Fun.protect
    ~finally:(fun () -> Flags.in_synterp_phase := old)
    f
[%%endif]

(* Entries registered at synterp time. *)
let constrexpr     = with_synterp (fun () -> Procq.eoi_entry Procq.Constr.term)
let ident          = with_synterp (fun () -> Procq.eoi_entry Procq.Constr.ident)
let qualid         = with_synterp (fun () -> Procq.eoi_entry Procq.Prim.qualid)
let match_pattern  = with_synterp (fun () -> Procq.eoi_entry Procq.Constr.cpattern)
let vernac_control = with_synterp (fun () -> Procq.eoi_entry Pvernac.Vernac_.vernac_control)
let ltac           = with_synterp (fun () -> Procq.eoi_entry Ltac_plugin.Pltac.tactic)
let ltac2          = with_synterp (fun () -> Procq.eoi_entry Ltac2_plugin.G_ltac2.ltac2_expr)

let parse_constrexpr ?loc s    = parse ?loc constrexpr s
let parse_ident ?loc s         = parse ?loc ident s
let parse_qualid ?loc s        = parse ?loc qualid s
let parse_vernac ?loc s        = parse ?loc vernac_control s
let parse_ltac ?loc s          = parse ?loc ltac s
let parse_ltac2 ?loc s         = parse ?loc ltac2 s
let parse_match_pattern ?loc s = parse ?loc match_pattern s

let glob_constr_of_string ?loc s =
  let parsed_term = parse_constrexpr ?loc s in
  Terms.Glob_constr.of_constrexpr parsed_term

let glob_pattern_of_string ?loc s =
  let parsed_pattern = parse_match_pattern ?loc s in
  Terms.Glob_constr.of_constrexpr ~pattern:true parsed_pattern

let constr_of_string ?loc s =
  let glob_constr = glob_constr_of_string ?loc s in
  Terms.Constr.of_glob_constr glob_constr

let open_constr_of_string ?loc s =
  let glob_constr = glob_constr_of_string ?loc s in
  Terms.Open_constr.of_glob_constr glob_constr

(** {1 Parsing with antiquotations} *)

(** {2 Generic arguments} *)

type genarg_antiquotation =
  [ `Constr of Terms.constr           (** [%{…}] or [%constr:{…}] *)
  | `Open_constr of Terms.open_constr (** [%open_constr:{…}] *)
  | `Preterm of Terms.glob_constr     (** [%preterm:{…}] *)
  | `Pattern of Terms.pattern         (** [%pattern:{…}]. Only allowed in [%pattern] quotations. *)
  ]

type antiquotation =
  [ genarg_antiquotation
  | `Expr of Terms.constrexpr (** [%expr:{…}] *)
  ]

(** As a performance optimization, we interpret antiquotations as
    generic arguments, so that we don't have to
    re-globalize/re-typecheck the given terms. *)

[%%if rocq <= (9, 2)]
type 'a genconstr = ('a, 'a, Util.Empty.t) Genarg.genarg_type
let create_uniform_genconstr name : 'a genconstr =
  let wit = Genarg.make0 name in
  let () = Genintern.register_intern0 wit (fun glob_sign v -> glob_sign, v) in
  let () = Gensubst.register_subst0 wit (fun _ v -> v) in
  wit
[%%else]
type 'a genconstr = ('a, 'a) GenConstr.tag
let create_uniform_genconstr name : 'a genconstr =
  Genintern.create_uniform_genconstr name
[%%endif]

let wit_preterm     : Terms.glob_constr genconstr = create_uniform_genconstr "%preterm"
let wit_constr      : Terms.constr genconstr      = create_uniform_genconstr "%constr"
let wit_open_constr : Terms.open_constr genconstr = create_uniform_genconstr "%open_constr"
let wit_pattern     : Terms.pattern genconstr     = create_uniform_genconstr "%pattern"

(** {3 In constrs} *)

let interp_constr_antiquotation ?loc ~poly:_ env sigma tycon c =
  let env = GlobEnv.renamed_env env in
  let judgment = Retyping.get_judgment_of env sigma c in
  match tycon with
  | None -> judgment, sigma
  | Some ty ->
     (* Recheck judgement against the typing condition. *)
     let sigma =
       try Evarconv.unify_leq_delay env sigma judgment.uj_type ty
       with Evarconv.UnableToUnify (sigma, e) ->
         Pretype_errors.error_actual_type ?loc env sigma judgment ty e
     in
     { judgment with uj_type = ty }, sigma

[%%if rocq >= (9, 2)]
let preterm_flags = Ltac2_plugin.Tac2core.preterm_flags
[%%else]
let preterm_flags =
  let open Pretyping in
  {
  use_coercions = true;
  use_typeclasses = Pretyping.NoUseTC;
  solve_unification_constraints = true;
  fail_evar = false;
  expand_evars = false;
  program_mode = false;
  polymorphic = false;
  undeclared_evars_patvars = false;
  patvars_abstract = false;
  unconstrained_sorts = false;
  }
[%%endif]

let interp_preterm_antiquotation ?loc ~poly:_ env sigma tycon t =
  let env = GlobEnv.renamed_env env in
  let open Pretyping in
  let tycon =
    match tycon with
    | Some ty -> OfType ty
    | None -> WithoutTypeConstraint
  in
  let sigma, t, ty =
    Pretyping.understand_tcc_ty
      ~flags:preterm_flags
      ~expected_type:tycon
      env sigma t
  in
  Environ.make_judge t ty, sigma

let () =
  GlobEnv.register_constr_interp0 wit_preterm     interp_preterm_antiquotation;
  GlobEnv.register_constr_interp0 wit_constr      interp_constr_antiquotation;
  GlobEnv.register_constr_interp0 wit_open_constr interp_constr_antiquotation

(** {3 In patterns} *)

[%%if rocq <= (9, 2)]
let id_intern ?loc:_ glob_sign x = glob_sign, x
[%%else]
let id_intern ?loc:_ _ x = x
[%%endif]

let () =
  Genintern.register_intern_pat wit_preterm     id_intern;
  Genintern.register_intern_pat wit_constr      id_intern;
  Genintern.register_intern_pat wit_open_constr id_intern;
  Genintern.register_intern_pat wit_pattern     id_intern

[%%if rocq >= (9, 2)]
let interp_preterm_pat env sigma ltac_map t =
  let _, pattern = Patternops.pattern_of_glob_constr env t in
  Patternops.interp_pattern env sigma ltac_map pattern
[%%else]
let interp_preterm_pat env _ _ t =
  let _, pattern = Patternops.pattern_of_glob_constr env t in
  pattern
[%%endif]

let () =
  Patternops.register_interp_pat wit_preterm     interp_preterm_pat;
  Patternops.register_interp_pat wit_constr      (fun env sigma _ c -> Patternops.pattern_of_constr env sigma c);
  Patternops.register_interp_pat wit_open_constr (fun env sigma _ c -> Patternops.pattern_of_constr env sigma c);
  Patternops.register_interp_pat wit_pattern     (fun _ _ _ p -> p)

(** {3 Printing} *)

[%%if rocq <= (9, 2)]
let register_printer wit printer =
  let printer x = Genprint.PrinterBasic (fun env sigma -> printer env sigma x) in
  Genprint.register_noval_print0 wit printer printer
[%%else]
let register_printer wit printer =
  let printer x = Genprint.PrinterBasic (fun env sigma -> printer env sigma x) in
  Genprint.register_constr_print wit printer printer
[%%endif]

let () =
  register_printer wit_preterm     Printer.pr_glob_constr_env;
  register_printer wit_constr      Printer.pr_econstr_env;
  register_printer wit_open_constr Printer.pr_econstr_env;
  register_printer wit_pattern     Printer.pr_constr_pattern_env

(** {2 Camlp5 grammar tricks} *)

(** Generic production rule for antiquotations:
    [[ [ "%{"; n = natural; "}" -> { Hole n } ] ]]
 *)
let antiquotation_production =
  let open Procq in
  Production.make
    (Rule.next
       (Rule.next
          (Rule.next (Procq.Rule.stop)
             ((Symbol.token (Tok.PKEYWORD ("%{")))))
          ((Symbol.nterm Prim.natural)))
       ((Symbol.token (Tok.PKEYWORD ("}")))))
    (fun _ n _ loc -> Hole.make ~loc n)

[%%if rocq >= (9, 2)]
let extend_grammar entry rule =
  Egramml.grammar_extend ~ignore_kw:false entry rule
[%%else]
let extend_grammar entry rule =
  Egramml.grammar_extend entry rule
[%%endif]

(** Execute function [f] where [entry] allows anti-quotations, which are
    replaced by holes. *)
let with_holes entry f =
  with_synterp (fun () ->
    let grammar_state = Procq.freeze () in
    let () = extend_grammar entry (Reuse (Some "0", [antiquotation_production])) in
    Fun.protect
      ~finally:(fun () -> Procq.unfreeze grammar_state)
      f
  )

(** {2 Quasiparsing methods} *)

[%%if rocq <= (9, 2)]
let genarg ?loc wit x =
  let genarg = Constrexpr.CGenarg (Genarg.GenArg (Genarg.rawwit wit, x)) in
  CAst.make ?loc genarg
[%%else]
let genarg ?loc wit x =
  let genarg = Constrexpr.CGenarg (GenConstr.Raw (wit, x)) in
  CAst.make ?loc genarg
[%%endif]

let antiquotation_to_constrexpr ?loc : antiquotation -> Terms.constrexpr = function
  | `Expr e        -> e
  | `Preterm p     -> genarg ?loc wit_preterm p
  | `Constr c      -> genarg ?loc wit_constr c
  | `Open_constr c -> genarg ?loc wit_open_constr c
  | `Pattern p     -> genarg ?loc wit_pattern p

let constrexpr_of_quasistring ?loc s =
  with_holes Procq.Constr.term (fun () -> parse_constrexpr ?loc s)

let pattern_of_quasistring ?loc s =
  (* We use term instead of cpattern, since the latter is an alias for the former
     that does not have grammar levels (and hence cannot be extended). *)
  with_holes Procq.Constr.term (fun () -> parse_match_pattern ?loc s)

let substitute_in_constrexpr term substitutions =
  Hole.fill_holes
    (fun ?loc (Hole n) -> antiquotation_to_constrexpr ?loc substitutions.(n))
    term

[%%if rocq <= (9, 2)]
let glob_genarg ?loc wit x =
  let open Glob_term in
  let genarg = GGenarg (Genarg.GenArg (Genarg.glbwit wit, x)) in
  DAst.make ?loc genarg

let intern_core glob_sign e =
  let env = glob_sign.Genintern.genv in
  let sigma = Evd.from_env env in
  Constrintern.intern_core WithoutTypeConstraint env sigma glob_sign.intern_sign e
[%%else]
let glob_genarg ?loc wit x =
  let open Glob_term in
  let genarg = GGenarg (GenConstr.Glb (wit, x)) in
  DAst.make ?loc genarg

let intern_core glob_sign e =
  Constrintern.intern_core WithoutTypeConstraint glob_sign e
[%%endif]

let antiquotation_to_glob_constr ?loc glob_sign : antiquotation -> Terms.glob_constr = function
  | `Expr e        -> intern_core glob_sign e
  | `Preterm e     -> e
  | `Constr c      -> glob_genarg ?loc wit_constr c
  | `Open_constr c -> glob_genarg ?loc wit_open_constr c
  | `Pattern p     -> glob_genarg ?loc wit_pattern p

let glob_constr_of_quasistring ?loc s =
  let partial_term = constrexpr_of_quasistring ?loc s in
  Terms.Glob_constr.of_constrexpr partial_term

let glob_pattern_of_quasistring ?loc s =
  let partial_pattern = pattern_of_quasistring ?loc s in
  Terms.Glob_constr.of_constrexpr ~pattern:true partial_pattern

let substitute_in_glob_constr glob_constr substitutions =
  Hole.fill_glob_holes
    (fun ?loc (Hole n) glob_sign -> antiquotation_to_glob_constr ?loc glob_sign substitutions.(n))
    glob_constr
