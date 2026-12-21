Erroneous interpolations in {%vernac|…|}.

Antiquotation kinds are not allowed:

  $ ppx_check <<EOF
  > let unknown_kind = {%vernac|Definition %ident:{name} := 0.|}
  > EOF
  File "test.ml", line 1, characters 40-46:
  1 | let unknown_kind = {%vernac|Definition %ident:{name} := 0.|}
                                              ^^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "ident:"

Unclosed interpolation:

  $ ppx_check <<EOF
  > let unclosed = {%vernac|x_%{n|}
  > EOF
  File "test.ml", line 1, characters 28-29:
  1 | let unclosed = {%vernac|x_%{n|}
                                  ^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Interpolation that is not a valid OCaml expression:

  $ ppx_check <<EOF
  > let invalid_expression = {%vernac|x_%{1 + }|}
  > EOF
  File "test.ml", line 1, characters 42-42:
  Error: Syntax error
  [2]

Empty interpolation:

  $ ppx_check <<EOF
  > let empty = {%vernac|x_%{}|}
  > EOF
  File "test.ml", line 1, characters 25-25:
  Error: Syntax error
  [2]
