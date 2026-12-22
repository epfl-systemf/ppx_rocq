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
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let conclusion_only =
    Ppx_rocq_runtime.Pattern_matching.match_goal ~reverse:false
      [(((let open Ppx_rocq_runtime.Pattern_matching in
            goal_pattern [] (match_pattern (pattern__000_ : _)))),
         ((fun _ -> fun _ -> fun _ -> ())))]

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
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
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
      let pattern__001_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__001_ : _)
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
      let pattern__002_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__002_ : _)
    end
  let hypothesis =
    Ppx_rocq_runtime.Pattern_matching.match_goal ~reverse:false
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
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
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
      let pattern__001_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__001_ : _)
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
      let pattern__002_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__002_ : _)
    end
  let hypotheses =
    Ppx_rocq_runtime.Pattern_matching.match_goal ~reverse:false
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
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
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
      let pattern__001_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__001_ : _)
    end
  let reversed =
    Ppx_rocq_runtime.Pattern_matching.match_goal ~reverse:true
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
