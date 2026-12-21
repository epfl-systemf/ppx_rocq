Compilation output of [match%rocq.lazy] on goals.

Conclusion only:

  $ ppx <<EOF
  > let conclusion_only = match%rocq.lazy goal with
  >   | _, {| True |} -> ()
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
                    bol_pos = 48;
                    bol_pos_last = 48;
                    bp = 57;
                    ep = 63
                  }) " True "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let conclusion_only =
    Proofview.Goal.enter_one
      (fun __goal ->
         Ppx_rocq_runtime.Pattern_matching.lazy_match_goal ~reverse:false
           (Proofview.Goal.concl __goal)
           [(((let* hypotheses = Ppx_rocq_runtime.Tactics.of_list []
                in
               let* conclusion =
                 let* pattern = (pattern__000_ : _)
                  in
                 Proofview.tclUNIT
                   (Ltac2_plugin.Tac2match.MatchPattern pattern)
                in Proofview.tclUNIT (hypotheses, conclusion))),
              ((fun __hyps -> fun _ -> fun _ -> ())))])

One hypothesis:

  $ ppx <<EOF
  > let hypothesis = match%rocq.lazy goal with
  >   | { h = {| ?x |} :: {| nat |} }, {| ?x = ?x |} -> h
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
                    bol_pos = 43;
                    bol_pos_last = 43;
                    bp = 55;
                    ep = 59
                  }) " ?x "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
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
                    bol_pos = 43;
                    bol_pos_last = 43;
                    bp = 67;
                    ep = 72
                  }) " nat "
    end
  open
    struct
      let pattern__001_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__001_ : _)
    end
  open
    struct
      let preterm__002_ =
        Ppx_rocq_runtime.Parsing.glob_pattern_of_string
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 2;
                    line_nb_last = 2;
                    bol_pos = 43;
                    bol_pos_last = 43;
                    bp = 80;
                    ep = 89
                  }) " ?x = ?x "
    end
  open
    struct
      let pattern__002_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__002_ : _)
    end
  let hypothesis =
    Proofview.Goal.enter_one
      (fun __goal ->
         Ppx_rocq_runtime.Pattern_matching.lazy_match_goal ~reverse:false
           (Proofview.Goal.concl __goal)
           [(((let* hypotheses =
                 Ppx_rocq_runtime.Tactics.of_list
                   [(let* binder =
                       let* value =
                         let* pattern = (pattern__000_ : _)
                          in
                         Proofview.tclUNIT
                           (Ltac2_plugin.Tac2match.MatchPattern pattern)
                        in Proofview.tclUNIT (Some value)
                      in
                     let* typ =
                       let* pattern = (pattern__001_ : _)
                        in
                       Proofview.tclUNIT
                         (Ltac2_plugin.Tac2match.MatchPattern pattern)
                      in Proofview.tclUNIT (binder, typ))]
                in
               let* conclusion =
                 let* pattern = (pattern__002_ : _)
                  in
                 Proofview.tclUNIT
                   (Ltac2_plugin.Tac2match.MatchPattern pattern)
                in Proofview.tclUNIT (hypotheses, conclusion))),
              ((fun __hyps ->
                  let (h, _, _) = __hyps.(0) in
                  fun _ ->
                    fun __subst ->
                      let x =
                        let open Names in
                          Id.Map.find (Id.of_string "x") __subst[@@ocaml.warning
                                                                  "-26"] in
                      h)))])

Several hypotheses:

  $ ppx <<EOF
  > let hypotheses = match%rocq.lazy goal with
  >   | { h1 = _ :: {| nat |}; h2 = {| ?y |} }, (Context {| ?y |} as c) -> (h1, h2, c)
  >   | { h = _ }, _ -> h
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
                    bol_pos = 43;
                    bol_pos_last = 43;
                    bp = 61;
                    ep = 66
                  }) " nat "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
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
                    bol_pos = 43;
                    bol_pos_last = 43;
                    bp = 77;
                    ep = 81
                  }) " ?y "
    end
  open
    struct
      let pattern__001_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__001_ : _)
    end
  open
    struct
      let preterm__002_ =
        Ppx_rocq_runtime.Parsing.glob_pattern_of_string
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 2;
                    line_nb_last = 2;
                    bol_pos = 43;
                    bol_pos_last = 43;
                    bp = 98;
                    ep = 102
                  }) " ?y "
    end
  open
    struct
      let pattern__002_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__002_ : _)
    end
  let hypotheses =
    Proofview.Goal.enter_one
      (fun __goal ->
         Ppx_rocq_runtime.Pattern_matching.lazy_match_goal ~reverse:false
           (Proofview.Goal.concl __goal)
           [(((let* hypotheses =
                 Ppx_rocq_runtime.Tactics.of_list
                   [(let* binder = Proofview.tclUNIT None
                      in
                     let* typ =
                       let* pattern = (pattern__000_ : _)
                        in
                       Proofview.tclUNIT
                         (Ltac2_plugin.Tac2match.MatchPattern pattern)
                      in Proofview.tclUNIT (binder, typ));
                   (let* binder =
                      let* value =
                        let* pattern = (pattern__001_ : _)
                         in
                        Proofview.tclUNIT
                          (Ltac2_plugin.Tac2match.MatchPattern pattern)
                       in Proofview.tclUNIT (Some value)
                     in
                    let* typ =
                      let* pattern = Ppx_rocq_runtime.Terms.Pattern.wildcard
                       in
                      Proofview.tclUNIT
                        (Ltac2_plugin.Tac2match.MatchPattern pattern)
                     in Proofview.tclUNIT (binder, typ))]
                in
               let* conclusion =
                 let* pattern = (pattern__002_ : _)
                  in
                 Proofview.tclUNIT
                   (Ltac2_plugin.Tac2match.MatchContext pattern)
                in Proofview.tclUNIT (hypotheses, conclusion))),
              ((fun __hyps ->
                  let (h1, _, _) = __hyps.(0) in
                  let (h2, _, _) = __hyps.(1) in
                  fun c ->
                    fun __subst ->
                      let y =
                        let open Names in
                          Id.Map.find (Id.of_string "y") __subst[@@ocaml.warning
                                                                  "-26"] in
                      (h1, h2, c))));
           (((let* hypotheses =
                Ppx_rocq_runtime.Tactics.of_list
                  [(let* binder = Proofview.tclUNIT None
                     in
                    let* typ =
                      let* pattern = Ppx_rocq_runtime.Terms.Pattern.wildcard
                       in
                      Proofview.tclUNIT
                        (Ltac2_plugin.Tac2match.MatchPattern pattern)
                     in Proofview.tclUNIT (binder, typ))]
               in
              let* conclusion =
                let* pattern = Ppx_rocq_runtime.Terms.Pattern.wildcard
                 in
                Proofview.tclUNIT (Ltac2_plugin.Tac2match.MatchPattern pattern)
               in Proofview.tclUNIT (hypotheses, conclusion))),
             ((fun __hyps -> let (h, _, _) = __hyps.(0) in fun _ -> fun _ -> h)))])

Reversed hypotheses:

  $ ppx <<EOF
  > let reversed = match%rocq.lazy reverse goal with
  >   | { h = {| ?x |} }, {| ?x |} -> h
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
                    bol_pos = 49;
                    bol_pos_last = 49;
                    bp = 61;
                    ep = 65
                  }) " ?x "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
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
                    bol_pos = 49;
                    bol_pos_last = 49;
                    bp = 73;
                    ep = 77
                  }) " ?x "
    end
  open
    struct
      let pattern__001_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__001_ : _)
    end
  let reversed =
    Proofview.Goal.enter_one
      (fun __goal ->
         Ppx_rocq_runtime.Pattern_matching.lazy_match_goal ~reverse:true
           (Proofview.Goal.concl __goal)
           [(((let* hypotheses =
                 Ppx_rocq_runtime.Tactics.of_list
                   [(let* binder =
                       let* value =
                         let* pattern = (pattern__000_ : _)
                          in
                         Proofview.tclUNIT
                           (Ltac2_plugin.Tac2match.MatchPattern pattern)
                        in Proofview.tclUNIT (Some value)
                      in
                     let* typ =
                       let* pattern = Ppx_rocq_runtime.Terms.Pattern.wildcard
                        in
                       Proofview.tclUNIT
                         (Ltac2_plugin.Tac2match.MatchPattern pattern)
                      in Proofview.tclUNIT (binder, typ))]
                in
               let* conclusion =
                 let* pattern = (pattern__001_ : _)
                  in
                 Proofview.tclUNIT
                   (Ltac2_plugin.Tac2match.MatchPattern pattern)
                in Proofview.tclUNIT (hypotheses, conclusion))),
              ((fun __hyps ->
                  let (h, _, _) = __hyps.(0) in
                  fun _ ->
                    fun __subst ->
                      let x =
                        let open Names in
                          Id.Map.find (Id.of_string "x") __subst[@@ocaml.warning
                                                                  "-26"] in
                      h)))])
