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
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let conclusion_only =
    Ppx_rocq_runtime.Pattern_matching.lazy_match_goal ~reverse:false
      [(((let open Ppx_rocq_runtime.Pattern_matching in
            goal_pattern [] (match_pattern (pattern__000_ : _)))),
         ((fun _ -> fun _ -> fun _ -> ())))]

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
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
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
      let pattern__001_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__001_ : _)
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
      let pattern__002_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__002_ : _)
    end
  let hypothesis =
    Ppx_rocq_runtime.Pattern_matching.lazy_match_goal ~reverse:false
      [(((let open Ppx_rocq_runtime.Pattern_matching in
            goal_pattern
              [hypothesis ~binder:(match_pattern (pattern__000_ : _))
                 (match_pattern (pattern__001_ : _))]
              (match_pattern (pattern__002_ : _)))),
         ((fun __hyps ->
             let [|(h, _, _)|] = __hyps[@@ocaml.warning "-8"] in
             fun _ ->
               fun __subst ->
                 let x = Ppx_rocq_runtime.Pattern_matching.get "x" __subst
                   [@@ocaml.warning "-26"] in
                 h)))]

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
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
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
      let pattern__001_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__001_ : _)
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
      let pattern__002_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__002_ : _)
    end
  let hypotheses =
    Ppx_rocq_runtime.Pattern_matching.lazy_match_goal ~reverse:false
      [(((let open Ppx_rocq_runtime.Pattern_matching in
            goal_pattern
              [hypothesis (match_pattern (pattern__000_ : _));
              hypothesis ~binder:(match_pattern (pattern__001_ : _))
                (match_pattern wildcard)] (match_context (pattern__002_ : _)))),
         ((fun __hyps ->
             let [|(h1, _, _);(h2, _, _)|] = __hyps[@@ocaml.warning "-8"] in
             fun c ->
               fun __subst ->
                 let y = Ppx_rocq_runtime.Pattern_matching.get "y" __subst
                   [@@ocaml.warning "-26"] in
                 (h1, h2, c))));
      (((let open Ppx_rocq_runtime.Pattern_matching in
           goal_pattern [hypothesis (match_pattern wildcard)]
             (match_pattern wildcard))),
        ((fun __hyps ->
            let [|(h, _, _)|] = __hyps[@@ocaml.warning "-8"] in
            fun _ -> fun _ -> h)))]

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
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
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
      let pattern__001_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__001_ : _)
    end
  let reversed =
    Ppx_rocq_runtime.Pattern_matching.lazy_match_goal ~reverse:true
      [(((let open Ppx_rocq_runtime.Pattern_matching in
            goal_pattern
              [hypothesis ~binder:(match_pattern (pattern__000_ : _))
                 (match_pattern wildcard)] (match_pattern (pattern__001_ : _)))),
         ((fun __hyps ->
             let [|(h, _, _)|] = __hyps[@@ocaml.warning "-8"] in
             fun _ ->
               fun __subst ->
                 let x = Ppx_rocq_runtime.Pattern_matching.get "x" __subst
                   [@@ocaml.warning "-26"] in
                 h)))]
