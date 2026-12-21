Erroneous antiquotations in {%expr| … |}.

Misspelled antiquotation kind:

  $ ppx_check <<EOF
  > let misspelled = {%expr| %exprr:{x} |}
  > EOF
  File "test.ml", line 1, characters 26-32:
  1 | let misspelled = {%expr| %exprr:{x} |}
                                ^^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "exprr:"
  Hint: Did you mean expr:?

Unknown antiquotation kind:

  $ ppx_check <<EOF
  > let unknown = {%expr| %foo:{x} |}
  > EOF
  File "test.ml", line 1, characters 23-27:
  1 | let unknown = {%expr| %foo:{x} |}
                             ^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "foo:"

Antiquotation kind that is not supported by this quotation:

  $ ppx_check <<EOF
  > let unsupported = {%expr| %pattern:{x} |}
  > EOF
  File "test.ml", line 1, characters 27-35:
  1 | let unsupported = {%expr| %pattern:{x} |}
                                 ^^^^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "pattern:"

Unclosed default antiquotation:

  $ ppx_check <<EOF
  > let unclosed = {%expr| 1 + %{x |}
  > EOF
  File "test.ml", line 1, characters 29-31:
  1 | let unclosed = {%expr| 1 + %{x |}
                                   ^^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Unclosed explicit antiquotation:

  $ ppx_check <<EOF
  > let unclosed_explicit = {%expr| 1 + %constr:{x |}
  > EOF
  File "test.ml", line 1, characters 45-47:
  1 | let unclosed_explicit = {%expr| 1 + %constr:{x |}
                                                   ^^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Malformed antiquotations are not antiquotations, and are left in the quoted text.

Missing colon:

  $ ppx <<EOF
  > let missing_colon = {%expr| %constr{x} |}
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
                    bp = 27;
                    ep = 39
                  }) " %constr{x} "
    end
  let missing_colon = (expr__000_ : _)

Invalid character in the kind:

  $ ppx <<EOF
  > let invalid_kind = {%expr| %co-nstr:{x} |}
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
                    bp = 26;
                    ep = 40
                  }) " %co-nstr:{x} "
    end
  let invalid_kind = (expr__000_ : _)

Empty kind:

  $ ppx <<EOF
  > let empty_kind = {%expr| %:{x} |}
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
                    bp = 24;
                    ep = 31
                  }) " %:{x} "
    end
  let empty_kind = (expr__000_ : _)

Lone percent sign:

  $ ppx <<EOF
  > let lone_percent = {%expr| 100 % 3 |}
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
                    bp = 26;
                    ep = 35
                  }) " 100 % 3 "
    end
  let lone_percent = (expr__000_ : _)

No braces:

  $ ppx <<EOF
  > let no_brace = {%expr| %constr: x |}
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
                    bp = 22;
                    ep = 34
                  }) " %constr: x "
    end
  let no_brace = (expr__000_ : _)

Antiquotation that is not a valid OCaml expression:

  $ ppx_check <<EOF
  > let invalid_expression = {%expr| %{1 + } + 1 |}
  > EOF
  File "test.ml", line 1, characters 39-39:
  Error: Syntax error
  [2]

Empty antiquotation:

  $ ppx_check <<EOF
  > let empty = {%expr| %{} + 1 |}
  > EOF
  File "test.ml", line 1, characters 22-22:
  Error: Syntax error
  [2]
