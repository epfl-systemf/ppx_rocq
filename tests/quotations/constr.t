Compilation output of {%constr| … |}.

Without antiquotations:

  $ ppx <<EOF
  > let plain = {%constr| 1 + 1 |}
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
                    bp = 21;
                    ep = 28
                  }) " 1 + 1 "
    end
  open
    struct
      let constr__000_ =
        Ppx_rocq_runtime.Tactics.memoize
          (Ppx_rocq_runtime.Terms.Constr.of_glob_constr (preterm__000_ : _))
    end
  let plain = (constr__000_ : _)

With a default antiquotation:

  $ ppx <<EOF
  > let antiquoted = {%constr| %{t} + 1 |}
  > EOF
  open
    struct
      let preterm__000_ =
        Ppx_rocq_runtime.Parsing.glob_constr_of_quasistring
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 26;
                    ep = 36
                  }) " %{0} + 1 "
    end
  open
    struct
      let constr__000_ s =
        Ppx_rocq_runtime.Terms.Constr.of_glob_constr
          (Ppx_rocq_runtime.Parsing.substitute_in_glob_constr
             (preterm__000_ : _) s)
    end
  let antiquoted =
    (constr__000_ : _) [|(`Constr (t : Ppx_rocq_runtime.Terms.constr))|]

With explicitly-kinded antiquotations:

  $ ppx <<EOF
  > let explicit = {%constr| %constr:{a} + %open_constr:{b} + %preterm:{c} + %expr:{d} |}
  > EOF
  open
    struct
      let preterm__000_ =
        Ppx_rocq_runtime.Parsing.glob_constr_of_quasistring
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 24;
                    ep = 83
                  }) " %{0} + %{1} + %{2} + %{3} "
    end
  open
    struct
      let constr__000_ s =
        Ppx_rocq_runtime.Terms.Constr.of_glob_constr
          (Ppx_rocq_runtime.Parsing.substitute_in_glob_constr
             (preterm__000_ : _) s)
    end
  let explicit =
    (constr__000_ : _)
      [|(`Constr (a : Ppx_rocq_runtime.Terms.constr));(`Open_constr
                                                         (b : Ppx_rocq_runtime.Terms.open_constr));(
        `Preterm (c : Ppx_rocq_runtime.Terms.glob_constr));(`Expr
                                                              (d : Ppx_rocq_runtime.Terms.constrexpr))|]

With a repeated antiquotation:

  $ ppx <<EOF
  > let repeated = {%constr| %{x} + %{y} + %{x} |}
  > EOF
  open
    struct
      let preterm__000_ =
        Ppx_rocq_runtime.Parsing.glob_constr_of_quasistring
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 24;
                    ep = 44
                  }) " %{0} + %{1} + %{2} "
    end
  open
    struct
      let constr__000_ s =
        Ppx_rocq_runtime.Terms.Constr.of_glob_constr
          (Ppx_rocq_runtime.Parsing.substitute_in_glob_constr
             (preterm__000_ : _) s)
    end
  let repeated =
    (constr__000_ : _)
      [|(`Constr (x : Ppx_rocq_runtime.Terms.constr));(`Constr
                                                         (y : Ppx_rocq_runtime.Terms.constr));(
        `Constr (x : Ppx_rocq_runtime.Terms.constr))|]
