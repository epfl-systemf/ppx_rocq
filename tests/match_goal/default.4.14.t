Compilation output of [match%rocq] on goals.

Conclusion only:

  $ ppx <<EOF
  > let conclusion_only = match%rocq goal with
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
                    bol_pos = 43;
                    bol_pos_last = 43;
                    bp = 52;
                    ep = 58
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
         Ppx_rocq_runtime.Pattern_matching.match_goal ~reverse:false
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
  > let hypothesis = match%rocq goal with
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
                    bol_pos = 38;
                    bol_pos_last = 38;
                    bp = 50;
                    ep = 54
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
                    bol_pos = 38;
                    bol_pos_last = 38;
                    bp = 62;
                    ep = 67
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
                    bol_pos = 38;
                    bol_pos_last = 38;
                    bp = 75;
                    ep = 84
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
         Ppx_rocq_runtime.Pattern_matching.match_goal ~reverse:false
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
  > let hypotheses = match%rocq goal with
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
                    bol_pos = 38;
                    bol_pos_last = 38;
                    bp = 56;
                    ep = 61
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
                    bol_pos = 38;
                    bol_pos_last = 38;
                    bp = 72;
                    ep = 76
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
                    bol_pos = 38;
                    bol_pos_last = 38;
                    bp = 93;
                    ep = 97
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
         Ppx_rocq_runtime.Pattern_matching.match_goal ~reverse:false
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
  > let reversed = match%rocq reverse goal with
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
                    bol_pos = 44;
                    bol_pos_last = 44;
                    bp = 56;
                    ep = 60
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
                    bol_pos = 44;
                    bol_pos_last = 44;
                    bp = 68;
                    ep = 72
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
         Ppx_rocq_runtime.Pattern_matching.match_goal ~reverse:true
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
