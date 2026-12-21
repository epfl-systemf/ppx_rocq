Erroneous antiquotations in {%constr| … |}.

Misspelled antiquotation kind:

  $ ppx_check <<EOF
  > let misspelled = {%constr| %constrr:{x} |}
  > EOF
  File "test.ml", line 1, characters 28-35:
  1 | let misspelled = {%constr| %constrr:{x} |}
                                  ^^^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "constrr"
  Hint: Did you mean constr?

Unknown antiquotation kind:

  $ ppx_check <<EOF
  > let unknown = {%constr| %foo:{x} |}
  > EOF
  File "test.ml", line 1, characters 25-28:
  1 | let unknown = {%constr| %foo:{x} |}
                               ^^^
  Warning 22 [preprocessor]: Unknown antiquotation "foo"

Antiquotation kind that is not supported by this quotation:

  $ ppx_check <<EOF
  > let unsupported = {%constr| %pattern:{x} |}
  > EOF
  File "test.ml", line 1, characters 29-36:
  1 | let unsupported = {%constr| %pattern:{x} |}
                                   ^^^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "pattern"

Unclosed default antiquotation:

  $ ppx_check <<EOF
  > let unclosed = {%constr| 1 + %{x |}
  > EOF
  File "test.ml", line 1, characters 29-33:
  1 | let unclosed = {%constr| 1 + %{x |}
                                   ^^^^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Unclosed explicit antiquotation:

  $ ppx_check <<EOF
  > let unclosed_explicit = {%constr| 1 + %constr:{x |}
  > EOF
  File "test.ml", line 1, characters 38-49:
  1 | let unclosed_explicit = {%constr| 1 + %constr:{x |}
                                            ^^^^^^^^^^^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Malformed antiquotations are not antiquotations, and are left in the quoted text.

Missing colon:

  $ ppx <<EOF
  > let missing_colon = {%constr| %constr{x} |}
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
                    bp = 29;
                    ep = 41
                  }) " %constr{x} "
    end
  open
    struct
      let constr__000_ =
        Ppx_rocq_runtime.Tactics.memoize
          (Ppx_rocq_runtime.Terms.Constr.of_glob_constr (preterm__000_ : _))
    end
  let missing_colon = (constr__000_ : _)

Invalid character in the kind:

  $ ppx <<EOF
  > let invalid_kind = {%constr| %co-nstr:{x} |}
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
                    bp = 28;
                    ep = 42
                  }) " %co-nstr:{x} "
    end
  open
    struct
      let constr__000_ =
        Ppx_rocq_runtime.Tactics.memoize
          (Ppx_rocq_runtime.Terms.Constr.of_glob_constr (preterm__000_ : _))
    end
  let invalid_kind = (constr__000_ : _)

Empty kind:

  $ ppx <<EOF
  > let empty_kind = {%constr| %:{x} |}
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
                  }) " %:{x} "
    end
  open
    struct
      let constr__000_ =
        Ppx_rocq_runtime.Tactics.memoize
          (Ppx_rocq_runtime.Terms.Constr.of_glob_constr (preterm__000_ : _))
    end
  let empty_kind = (constr__000_ : _)

Lone percent sign:

  $ ppx <<EOF
  > let lone_percent = {%constr| 100 % 3 |}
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
                    bp = 28;
                    ep = 37
                  }) " 100 % 3 "
    end
  open
    struct
      let constr__000_ =
        Ppx_rocq_runtime.Tactics.memoize
          (Ppx_rocq_runtime.Terms.Constr.of_glob_constr (preterm__000_ : _))
    end
  let lone_percent = (constr__000_ : _)

No braces:

  $ ppx <<EOF
  > let no_brace = {%constr| %constr: x |}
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
                    bp = 24;
                    ep = 36
                  }) " %constr: x "
    end
  open
    struct
      let constr__000_ =
        Ppx_rocq_runtime.Tactics.memoize
          (Ppx_rocq_runtime.Terms.Constr.of_glob_constr (preterm__000_ : _))
    end
  let no_brace = (constr__000_ : _)

Antiquotation that is not a valid OCaml expression:

  $ ppx_check <<EOF
  > let invalid_expression = {%constr| %{1 + } + 1 |}
  > EOF
  File "test.ml", line 1, characters 41-41:
  Error: Syntax error
  [2]

Empty antiquotation:

  $ ppx_check <<EOF
  > let empty = {%constr| %{} + 1 |}
  > EOF
  File "test.ml", line 1, characters 24-24:
  Error: Syntax error
  [2]
