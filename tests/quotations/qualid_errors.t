Erroneous interpolations in {%qualid|…|}.

Antiquotation kinds are not allowed:

  $ ppx_check <<EOF
  > let unknown_kind = {%qualid|%constr:{m}.add|}
  > EOF
  File "test.ml", line 1, characters 29-36:
  1 | let unknown_kind = {%qualid|%constr:{m}.add|}
                                   ^^^^^^^
  Warning 22 [preprocessor]: Unknown antiquotation "constr:"

Unclosed interpolation:

  $ ppx_check <<EOF
  > let unclosed = {%qualid|x_%{n|}
  > EOF
  File "test.ml", line 1, characters 28-29:
  1 | let unclosed = {%qualid|x_%{n|}
                                  ^
  Error: Unclosed antiquotation
         Hint: close the antiquotation with '}'
  [2]

Interpolation that is not a valid OCaml expression:

  $ ppx_check <<EOF
  > let invalid_expression = {%qualid|x_%{1 + }|}
  > EOF
  File "test.ml", line 1, characters 42-42:
  Error: Syntax error
  [2]

Empty interpolation:

  $ ppx_check <<EOF
  > let empty = {%qualid|x_%{}|}
  > EOF
  File "test.ml", line 1, characters 25-25:
  Error: Syntax error
  [2]
