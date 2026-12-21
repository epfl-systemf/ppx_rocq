Erroneous interpolations in {%ident|…|}.

Antiquotation kinds are not allowed:

  $ ppx_check <<EOF
  > let unknown_kind = {%ident|x_%expr:{n}|}
  > EOF
  File "test.ml", line 1, characters 30-35:
  1 | let unknown_kind = {%ident|x_%expr:{n}|}
                                    ^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "expr:"

Unclosed interpolation:

  $ ppx_check <<EOF
  > let unclosed = {%ident|x_%{n|}
  > EOF
  File "test.ml", line 1, characters 27-28:
  1 | let unclosed = {%ident|x_%{n|}
                                 ^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Interpolation that is not a valid OCaml expression:

  $ ppx_check <<EOF
  > let invalid_expression = {%ident|x_%{1 + }|}
  > EOF
  File "test.ml", line 1, characters 41-41:
  Error: Syntax error
  [2]

Empty interpolation:

  $ ppx_check <<EOF
  > let empty = {%ident|x_%{}|}
  > EOF
  File "test.ml", line 1, characters 24-24:
  Error: Syntax error
  [2]
