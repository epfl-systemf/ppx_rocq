Compilation output of {%preterm| … |}.

Without antiquotations:

  $ ppx <<EOF
  > let plain = {%preterm| forall x : nat, x = x |}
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
                    bp = 22;
                    ep = 45
                  }) " forall x : nat, x = x "
    end
  let plain = (preterm__000_ : _)

With a default antiquotation:

  $ ppx <<EOF
  > let antiquoted = {%preterm| %{t} + 1 |}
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
                    bp = 27;
                    ep = 37
                  }) " %{0} + 1 "
    end
  let antiquoted =
    Ppx_rocq_runtime.Parsing.substitute_in_glob_constr (preterm__000_ : 
      _) [|(`Preterm (t : Ppx_rocq_runtime.Terms.glob_constr))|]

With explicitly-kinded antiquotations:

  $ ppx <<EOF
  > let explicit = {%preterm| %constr:{a} + %open_constr:{b} + %preterm:{c} + %expr:{d} |}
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
                    bp = 25;
                    ep = 84
                  }) " %{0} + %{1} + %{2} + %{3} "
    end
  let explicit =
    Ppx_rocq_runtime.Parsing.substitute_in_glob_constr (preterm__000_ : 
      _)
      [|(`Constr (a : Ppx_rocq_runtime.Terms.constr));(`Open_constr
                                                         (b : Ppx_rocq_runtime.Terms.open_constr));(
        `Preterm (c : Ppx_rocq_runtime.Terms.glob_constr));(`Expr
                                                              (d : Ppx_rocq_runtime.Terms.constrexpr))|]

With a repeated antiquotation:

  $ ppx <<EOF
  > let repeated = {%preterm| %{x} + %{y} + %{x} |}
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
                    bp = 25;
                    ep = 45
                  }) " %{0} + %{1} + %{2} "
    end
  let repeated =
    Ppx_rocq_runtime.Parsing.substitute_in_glob_constr (preterm__000_ : 
      _)
      [|(`Preterm (x : Ppx_rocq_runtime.Terms.glob_constr));(`Preterm
                                                               (y : Ppx_rocq_runtime.Terms.glob_constr));(
        `Preterm (x : Ppx_rocq_runtime.Terms.glob_constr))|]
