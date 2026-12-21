Compilation output of {%expr| … |}.

Without antiquotations:

  $ ppx <<EOF
  > let plain = {%expr| 1 + 1 |}
  > EOF
  open
    struct
      let expr__000_ =
        Ppx_rocq_runtime.Parsing.parse_constrexpr
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 19;
                    ep = 26
                  }) " 1 + 1 "
    end
  let plain = (expr__000_ : _)

With a default antiquotation:

  $ ppx <<EOF
  > let antiquoted = {%expr| %{t} + 1 |}
  > EOF
  open
    struct
      let expr__000_ =
        Ppx_rocq_runtime.Parsing.constrexpr_of_quasistring
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 24;
                    ep = 34
                  }) " %{0} + 1 "
    end
  let antiquoted =
    Ppx_rocq_runtime.Parsing.substitute_in_constrexpr (expr__000_ : _)
      [|(`Expr (t : Ppx_rocq_runtime.Terms.constrexpr))|]

With explicitly-kinded antiquotations:

  $ ppx <<EOF
  > let explicit = {%expr| %constr:{a} + %open_constr:{b} + %preterm:{c} + %expr:{d} |}
  > EOF
  open
    struct
      let expr__000_ =
        Ppx_rocq_runtime.Parsing.constrexpr_of_quasistring
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 22;
                    ep = 81
                  }) " %{0} + %{1} + %{2} + %{3} "
    end
  let explicit =
    Ppx_rocq_runtime.Parsing.substitute_in_constrexpr (expr__000_ : _)
      [|(`Constr (a : Ppx_rocq_runtime.Terms.constr));(`Open_constr
                                                         (b : Ppx_rocq_runtime.Terms.open_constr));(
        `Preterm (c : Ppx_rocq_runtime.Terms.glob_constr));(`Expr
                                                              (d : Ppx_rocq_runtime.Terms.constrexpr))|]

With a repeated antiquotation:

  $ ppx <<EOF
  > let repeated = {%expr| %{x} + %{y} + %{x} |}
  > EOF
  open
    struct
      let expr__000_ =
        Ppx_rocq_runtime.Parsing.constrexpr_of_quasistring
          ~loc:(let open Loc in
                  {
                    fname = (InFile { dirpath = None; file = "test.ml" });
                    line_nb = 1;
                    line_nb_last = 1;
                    bol_pos = 0;
                    bol_pos_last = 0;
                    bp = 22;
                    ep = 42
                  }) " %{0} + %{1} + %{2} "
    end
  let repeated =
    Ppx_rocq_runtime.Parsing.substitute_in_constrexpr (expr__000_ : _)
      [|(`Expr (x : Ppx_rocq_runtime.Terms.constrexpr));(`Expr
                                                           (y : Ppx_rocq_runtime.Terms.constrexpr));(
        `Expr (x : Ppx_rocq_runtime.Terms.constrexpr))|]
