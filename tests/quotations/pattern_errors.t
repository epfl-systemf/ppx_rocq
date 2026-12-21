Erroneous antiquotations in {%pattern| … |}.

Misspelled antiquotation kind:

  $ ppx_check <<EOF
  > let misspelled = {%pattern| %patern:{x} |}
  > EOF
  File "test.ml", line 1, characters 29-35:
  1 | let misspelled = {%pattern| %patern:{x} |}
                                   ^^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "patern"

Unknown antiquotation kind:

  $ ppx_check <<EOF
  > let unknown = {%pattern| %foo:{x} |}
  > EOF
  File "test.ml", line 1, characters 26-29:
  1 | let unknown = {%pattern| %foo:{x} |}
                                ^^^
  Warning 22 [preprocessor]: Unknown antiquotation "foo"

Unclosed default antiquotation:

  $ ppx_check <<EOF
  > let unclosed = {%pattern| 1 + %{x |}
  > EOF
  File "test.ml", line 1, characters 30-34:
  1 | let unclosed = {%pattern| 1 + %{x |}
                                    ^^^^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Unclosed explicit antiquotation:

  $ ppx_check <<EOF
  > let unclosed_explicit = {%pattern| 1 + %constr:{x |}
  > EOF
  File "test.ml", line 1, characters 39-50:
  1 | let unclosed_explicit = {%pattern| 1 + %constr:{x |}
                                             ^^^^^^^^^^^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Malformed antiquotations are not antiquotations, and are left in the quoted text.

Missing colon:

  $ ppx <<EOF
  > let missing_colon = {%pattern| %constr{x} |}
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
                    bp = 30;
                    ep = 42
                  }) " %constr{x} "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let missing_colon = (pattern__000_ : _)

Invalid character in the kind:

  $ ppx <<EOF
  > let invalid_kind = {%pattern| %co-nstr:{x} |}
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
                    bp = 29;
                    ep = 43
                  }) " %co-nstr:{x} "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let invalid_kind = (pattern__000_ : _)

Empty kind:

  $ ppx <<EOF
  > let empty_kind = {%pattern| %:{x} |}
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
                    bp = 27;
                    ep = 34
                  }) " %:{x} "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let empty_kind = (pattern__000_ : _)

Lone percent sign:

  $ ppx <<EOF
  > let lone_percent = {%pattern| 100 % 3 |}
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
                    bp = 29;
                    ep = 38
                  }) " 100 % 3 "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let lone_percent = (pattern__000_ : _)

No braces:

  $ ppx <<EOF
  > let no_brace = {%pattern| %constr: x |}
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
                    bp = 25;
                    ep = 37
                  }) " %constr: x "
    end
  open
    struct
      let pattern__000_ =
        Ppx_rocq_runtime.Terms.Pattern.of_glob_constr (preterm__000_ : _)
    end
  let no_brace = (pattern__000_ : _)

Antiquotation that is not a valid OCaml expression:

  $ ppx_check <<EOF
  > let invalid_expression = {%pattern| %{1 + } + 1 |}
  > EOF
  File "test.ml", line 1, characters 42-42:
  Error: Syntax error
  [2]

Empty antiquotation:

  $ ppx_check <<EOF
  > let empty = {%pattern| %{} + 1 |}
  > EOF
  File "test.ml", line 1, characters 25-25:
  Error: Syntax error
  [2]
