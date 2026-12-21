Compilation output of {%open_constr| … |}.

Without antiquotations:

  $ ppx <<EOF
  > let plain = {%open_constr| _ + 1 |}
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
                    bp = 26;
                    ep = 33
                  }) " _ + 1 "
    end
  open
    struct
      let open_constr__000_ =
        Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr (preterm__000_ : _)
    end
  let plain = (open_constr__000_ : _)

With a default antiquotation:

  $ ppx <<EOF
  > let antiquoted = {%open_constr| %{t} + 1 |}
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
                    bp = 31;
                    ep = 41
                  }) " %{0} + 1 "
    end
  open
    struct
      let open_constr__000_ s =
        Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr
          (Ppx_rocq_runtime.Parsing.substitute_in_glob_constr
             (preterm__000_ : _) s)
    end
  let antiquoted =
    (open_constr__000_ : _)
      [|(`Open_constr (t : Ppx_rocq_runtime.Terms.open_constr))|]

With explicitly-kinded antiquotations:

  $ ppx <<EOF
  > let explicit = {%open_constr| %constr:{a} + %open_constr:{b} + %preterm:{c} + %expr:{d} |}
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
                    bp = 29;
                    ep = 88
                  }) " %{0} + %{1} + %{2} + %{3} "
    end
  open
    struct
      let open_constr__000_ s =
        Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr
          (Ppx_rocq_runtime.Parsing.substitute_in_glob_constr
             (preterm__000_ : _) s)
    end
  let explicit =
    (open_constr__000_ : _)
      [|(`Constr (a : Ppx_rocq_runtime.Terms.constr));(`Open_constr
                                                         (b : Ppx_rocq_runtime.Terms.open_constr));(
        `Preterm (c : Ppx_rocq_runtime.Terms.glob_constr));(`Expr
                                                              (d : Ppx_rocq_runtime.Terms.constrexpr))|]

With a repeated antiquotation:

  $ ppx <<EOF
  > let repeated = {%open_constr| %{x} + %{y} + %{x} |}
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
                    bp = 29;
                    ep = 49
                  }) " %{0} + %{1} + %{2} "
    end
  open
    struct
      let open_constr__000_ s =
        Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr
          (Ppx_rocq_runtime.Parsing.substitute_in_glob_constr
             (preterm__000_ : _) s)
    end
  let repeated =
    (open_constr__000_ : _)
      [|(`Open_constr (x : Ppx_rocq_runtime.Terms.open_constr));(`Open_constr
                                                                   (y : 
                                                                   Ppx_rocq_runtime.Terms.open_constr));(
        `Open_constr (x : Ppx_rocq_runtime.Terms.open_constr))|]
