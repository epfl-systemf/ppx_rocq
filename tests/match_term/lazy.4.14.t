Compilation output of [match%rocq.lazy] on terms.

Literal scrutinee:

  $ ppx <<EOF
  > let literal = match%rocq.lazy {| 1 + 1 |} with
  >   | {| ?x + _ |} -> x
  > EOF
  open
    struct
      let preterm__000_ =
        Ppx_rocq_runtime.Parsing.glob_constr_of_string
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 30;
                    ep = 41
                  }) " 1 + 1 "
    end
  open
    struct
      let constr__000_ =
        Ppx_rocq_runtime.Tactics.memoize
          (Ppx_rocq_runtime.Terms.Constr.of_glob_constr (preterm__000_ : _))
    end
  open
    struct
      let preterm__001_ =
        Ppx_rocq_runtime.Parsing.glob_pattern_of_string
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 2;
                    line_nb_last = 2;
                    bol_pos = 47;
                    bol_pos_last = 47;
                    bp = 53;
                    ep = 61
                  }) " ?x + _ "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__001_ : _)
    end
  let literal =
    let* __scrutinee = (constr__000_ : _)
     in
    Ppx_rocq_runtime.Pattern_matching.lazy_match_term __scrutinee
      [(((let* pattern = (pattern__000_ : _)
           in Proofview.tclUNIT (Ltac2_plugin.Tac2match.MatchPattern pattern))),
         ((fun _ ->
             fun __subst ->
               let x = let open Names in Id.Map.find (Id.of_string "x") __subst in
               x)))]

Expression scrutinee:

  $ ppx <<EOF
  > let expression = match%rocq.lazy t with
  >   | {| ?x + ?y |} -> (x, y)
  >   | _ -> (t, t)
  > EOF
  open
    struct
      let preterm__000_ =
        Ppx_rocq_runtime.Parsing.glob_pattern_of_string
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 2;
                    line_nb_last = 2;
                    bol_pos = 40;
                    bol_pos_last = 40;
                    bp = 46;
                    ep = 55
                  }) " ?x + ?y "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let expression =
    Ppx_rocq_runtime.Pattern_matching.lazy_match_term t
      [(((let* pattern = (pattern__000_ : _)
           in Proofview.tclUNIT (Ltac2_plugin.Tac2match.MatchPattern pattern))),
         ((fun _ ->
             fun __subst ->
               let x = let open Names in Id.Map.find (Id.of_string "x") __subst in
               let y = let open Names in Id.Map.find (Id.of_string "y") __subst in
               (x, y))));
      (((let* pattern = Ppx_rocq_runtime.Terms.Pattern.wildcard
          in Proofview.tclUNIT (Ltac2_plugin.Tac2match.MatchPattern pattern))),
        ((fun _ -> fun _ -> (t, t))))]

Non-linear pattern variable:

  $ ppx <<EOF
  > let non_linear = match%rocq.lazy t with
  >   | {| ?x + ?x |} -> x
  > EOF
  open
    struct
      let preterm__000_ =
        Ppx_rocq_runtime.Parsing.glob_pattern_of_string
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 2;
                    line_nb_last = 2;
                    bol_pos = 40;
                    bol_pos_last = 40;
                    bp = 46;
                    ep = 55
                  }) " ?x + ?x "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let non_linear =
    Ppx_rocq_runtime.Pattern_matching.lazy_match_term t
      [(((let* pattern = (pattern__000_ : _)
           in Proofview.tclUNIT (Ltac2_plugin.Tac2match.MatchPattern pattern))),
         ((fun _ ->
             fun __subst ->
               let x = let open Names in Id.Map.find (Id.of_string "x") __subst
                 [@@ocaml.warning "-26"] in
               x)))]

Context patterns:

  $ ppx <<EOF
  > let context = match%rocq.lazy t with
  >   | Context {| ?x + _ |} as ctx -> (ctx, x)
  >   | Context _ -> assert false
  > EOF
  open
    struct
      let preterm__000_ =
        Ppx_rocq_runtime.Parsing.glob_pattern_of_string
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 2;
                    line_nb_last = 2;
                    bol_pos = 37;
                    bol_pos_last = 37;
                    bp = 51;
                    ep = 59
                  }) " ?x + _ "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let context =
    Ppx_rocq_runtime.Pattern_matching.lazy_match_term t
      [(((let* pattern = (pattern__000_ : _)
           in Proofview.tclUNIT (Ltac2_plugin.Tac2match.MatchContext pattern))),
         ((fun ctx ->
             fun __subst ->
               let x = let open Names in Id.Map.find (Id.of_string "x") __subst in
               (ctx, x))));
      (((let* pattern = Ppx_rocq_runtime.Terms.Pattern.wildcard
          in Proofview.tclUNIT (Ltac2_plugin.Tac2match.MatchContext pattern))),
        ((fun _ -> fun _ -> assert false)))]
