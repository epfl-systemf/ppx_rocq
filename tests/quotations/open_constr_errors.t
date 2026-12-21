Erroneous antiquotations in {%open_constr| … |}.

Misspelled antiquotation kind:

  $ ppx_check <<EOF
  > let misspelled = {%open_constr| %open_constrr:{x} |}
  > EOF
  File "test.ml", line 1, characters 33-45:
  1 | let misspelled = {%open_constr| %open_constrr:{x} |}
                                       ^^^^^^^^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "open_constrr"
  Hint: Did you mean open_constr?

Unknown antiquotation kind:

  $ ppx_check <<EOF
  > let unknown = {%open_constr| %foo:{x} |}
  > EOF
  File "test.ml", line 1, characters 30-33:
  1 | let unknown = {%open_constr| %foo:{x} |}
                                    ^^^
  Warning 22 [preprocessor]: Unknown antiquotation "foo"

Antiquotation kind that is not supported by this quotation:

  $ ppx_check <<EOF
  > let unsupported = {%open_constr| %pattern:{x} |}
  > EOF
  File "test.ml", line 1, characters 34-41:
  1 | let unsupported = {%open_constr| %pattern:{x} |}
                                        ^^^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "pattern"

Unclosed default antiquotation:

  $ ppx_check <<EOF
  > let unclosed = {%open_constr| 1 + %{x |}
  > EOF
  File "test.ml", line 1, characters 34-38:
  1 | let unclosed = {%open_constr| 1 + %{x |}
                                        ^^^^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Unclosed explicit antiquotation:

  $ ppx_check <<EOF
  > let unclosed_explicit = {%open_constr| 1 + %constr:{x |}
  > EOF
  File "test.ml", line 1, characters 43-54:
  1 | let unclosed_explicit = {%open_constr| 1 + %constr:{x |}
                                                 ^^^^^^^^^^^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Malformed antiquotations are not antiquotations, and are left in the quoted text.

Missing colon:

  $ ppx <<EOF
  > let missing_colon = {%open_constr| %constr{x} |}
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
                    bp = 34;
                    ep = 46
                  }) " %constr{x} "
    end
  open
    struct
      let open_constr__000_ =
        Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr (preterm__000_ : _)
    end
  let missing_colon = (open_constr__000_ : _)

Invalid character in the kind:

  $ ppx <<EOF
  > let invalid_kind = {%open_constr| %co-nstr:{x} |}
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
                    bp = 33;
                    ep = 47
                  }) " %co-nstr:{x} "
    end
  open
    struct
      let open_constr__000_ =
        Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr (preterm__000_ : _)
    end
  let invalid_kind = (open_constr__000_ : _)

Empty kind:

  $ ppx <<EOF
  > let empty_kind = {%open_constr| %:{x} |}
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
                    bp = 31;
                    ep = 38
                  }) " %:{x} "
    end
  open
    struct
      let open_constr__000_ =
        Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr (preterm__000_ : _)
    end
  let empty_kind = (open_constr__000_ : _)

Lone percent sign:

  $ ppx <<EOF
  > let lone_percent = {%open_constr| 100 % 3 |}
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
                    bp = 33;
                    ep = 42
                  }) " 100 % 3 "
    end
  open
    struct
      let open_constr__000_ =
        Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr (preterm__000_ : _)
    end
  let lone_percent = (open_constr__000_ : _)

No braces:

  $ ppx <<EOF
  > let no_brace = {%open_constr| %constr: x |}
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
                  }) " %constr: x "
    end
  open
    struct
      let open_constr__000_ =
        Ppx_rocq_runtime.Terms.Open_constr.of_glob_constr (preterm__000_ : _)
    end
  let no_brace = (open_constr__000_ : _)

Antiquotation that is not a valid OCaml expression:

  $ ppx_check <<EOF
  > let invalid_expression = {%open_constr| %{1 + } + 1 |}
  > EOF
  File "test.ml", line 1, characters 46-46:
  Error: Syntax error
  [2]

Empty antiquotation:

  $ ppx_check <<EOF
  > let empty = {%open_constr| %{} + 1 |}
  > EOF
  File "test.ml", line 1, characters 29-29:
  Error: Syntax error
  [2]
