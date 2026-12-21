Compilation output of {%pattern| … |}.

Without antiquotations:

  $ ppx <<EOF
  > let plain = {%pattern| ?x + ?y |}
  > EOF
  open
    struct
      let preterm__000_ =
        Ppx_rocq_runtime.Parsing.glob_pattern_of_string
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 22;
                    ep = 31
                  }) " ?x + ?y "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let plain = (pattern__000_ : _)

With a default antiquotation:

  $ ppx <<EOF
  > let antiquoted = {%pattern| %{t} + ?y |}
  > EOF
  open
    struct
      let preterm__000_ =
        Ppx_rocq_runtime.Parsing.glob_pattern_of_quasistring
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 27;
                    ep = 38
                  }) " %{0} + ?y "
    end
  open
    struct
      let pattern__000_ s =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr
          (Ppx_rocq_runtime.Parsing.substitute_in_glob_constr
             (preterm__000_ : _) s)
    end
  let antiquoted =
    (pattern__000_ : _) [|(`Pattern (t : Ppx_rocq_runtime.Terms.pattern))|]

With explicitly-kinded antiquotations:

  $ ppx <<EOF
  > let explicit = {%pattern| %pattern:{p} + %constr:{a} + %open_constr:{b} + %preterm:{c} + %expr:{d} |}
  > EOF
  open
    struct
      let preterm__000_ =
        Ppx_rocq_runtime.Parsing.glob_pattern_of_quasistring
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 25;
                    ep = 99
                  }) " %{0} + %{1} + %{2} + %{3} + %{4} "
    end
  open
    struct
      let pattern__000_ s =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr
          (Ppx_rocq_runtime.Parsing.substitute_in_glob_constr
             (preterm__000_ : _) s)
    end
  let explicit =
    (pattern__000_ : _)
      [|(`Pattern (p : Ppx_rocq_runtime.Terms.pattern));(`Constr
                                                           (a : Ppx_rocq_runtime.Terms.constr));(
        `Open_constr (b : Ppx_rocq_runtime.Terms.open_constr));(`Preterm
                                                                  (c : 
                                                                  Ppx_rocq_runtime.Terms.glob_constr));(
        `Expr (d : Ppx_rocq_runtime.Terms.constrexpr))|]

With a repeated antiquotation:

  $ ppx <<EOF
  > let repeated = {%pattern| %{x} + %{y} + %{x} |}
  > EOF
  open
    struct
      let preterm__000_ =
        Ppx_rocq_runtime.Parsing.glob_pattern_of_quasistring
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 25;
                    ep = 45
                  }) " %{0} + %{1} + %{2} "
    end
  open
    struct
      let pattern__000_ s =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr
          (Ppx_rocq_runtime.Parsing.substitute_in_glob_constr
             (preterm__000_ : _) s)
    end
  let repeated =
    (pattern__000_ : _)
      [|(`Pattern (x : Ppx_rocq_runtime.Terms.pattern));(`Pattern
                                                           (y : Ppx_rocq_runtime.Terms.pattern));(
        `Pattern (x : Ppx_rocq_runtime.Terms.pattern))|]
