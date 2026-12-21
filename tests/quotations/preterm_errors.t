Erroneous antiquotations in {%preterm| … |}.

Misspelled antiquotation kind:

  $ ppx_check <<EOF
  > let misspelled = {%preterm| %preterm_:{x} |}
  > EOF
  File "test.ml", line 1, characters 29-38:
  1 | let misspelled = {%preterm| %preterm_:{x} |}
                                   ^^^^^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "preterm_:"
  Hint: Did you mean preterm:?

Unknown antiquotation kind:

  $ ppx_check <<EOF
  > let unknown = {%preterm| %foo:{x} |}
  > EOF
  File "test.ml", line 1, characters 26-30:
  1 | let unknown = {%preterm| %foo:{x} |}
                                ^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "foo:"

Antiquotation kind that is not supported by this quotation:

  $ ppx_check <<EOF
  > let unsupported = {%preterm| %pattern:{x} |}
  > EOF
  File "test.ml", line 1, characters 30-38:
  1 | let unsupported = {%preterm| %pattern:{x} |}
                                    ^^^^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "pattern:"

Unclosed default antiquotation:

  $ ppx_check <<EOF
  > let unclosed = {%preterm| 1 + %{x |}
  > EOF
  File "test.ml", line 1, characters 32-34:
  1 | let unclosed = {%preterm| 1 + %{x |}
                                      ^^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Unclosed explicit antiquotation:

  $ ppx_check <<EOF
  > let unclosed_explicit = {%preterm| 1 + %constr:{x |}
  > EOF
  File "test.ml", line 1, characters 48-50:
  1 | let unclosed_explicit = {%preterm| 1 + %constr:{x |}
                                                      ^^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Malformed antiquotations are left in the text literally.

Missing colon:

  $ ppx <<EOF
  > let missing_colon = {%preterm| %constr{x} |}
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
                    bp = 30;
                    ep = 42
                  }) " %constr{x} "
    end
  let missing_colon = (preterm__000_ : _)

Invalid character in the kind:

  $ ppx <<EOF
  > let invalid_kind = {%preterm| %co-nstr:{x} |}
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
                    ep = 43
                  }) " %co-nstr:{x} "
    end
  let invalid_kind = (preterm__000_ : _)

Empty kind:

  $ ppx <<EOF
  > let empty_kind = {%preterm| %:{x} |}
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
                    bp = 27;
                    ep = 34
                  }) " %:{x} "
    end
  let empty_kind = (preterm__000_ : _)

Lone percent sign:

  $ ppx <<EOF
  > let lone_percent = {%preterm| 100 % 3 |}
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
                    ep = 38
                  }) " 100 % 3 "
    end
  let lone_percent = (preterm__000_ : _)

No braces:

  $ ppx <<EOF
  > let no_brace = {%preterm| %constr: x |}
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
                    bp = 25;
                    ep = 37
                  }) " %constr: x "
    end
  let no_brace = (preterm__000_ : _)

Antiquotation that is not a valid OCaml expression:

  $ ppx_check <<EOF
  > let invalid_expression = {%preterm| %{1 + } + 1 |}
  > EOF
  File "test.ml", line 1, characters 42-42:
  Error: Syntax error
  [2]

Empty antiquotation:

  $ ppx_check <<EOF
  > let empty = {%preterm| %{} + 1 |}
  > EOF
  File "test.ml", line 1, characters 25-25:
  Error: Syntax error
  [2]
