Malformed term-matching cases.

Pattern that is not a string:

  $ ppx_check <<EOF
  > let not_a_string = match%rocq t with
  >   | 42 -> ()
  > EOF
  File "test.ml", line 2, characters 4-6:
  2 |   | 42 -> ()
          ^^
  Error: string expected
  [2]

Context argument that is not a string:

  $ ppx_check <<EOF
  > let context_not_a_string = match%rocq t with
  >   | Context 42 -> ()
  > EOF
  File "test.ml", line 2, characters 12-14:
  2 |   | Context 42 -> ()
                  ^^
  Error: string expected
  [2]

Guard:

  $ ppx_check <<EOF
  > let guard = match%rocq t with
  >   | {| ?x |} when true -> x
  > EOF
  File "test.ml", lines 1-2, characters 12-27:
  1 | ............match%rocq t with
  2 |   | {| ?x |} when true -> x
  Error: None expected
  [2]

Variable pattern:

  $ ppx_check <<EOF
  > let variable_pattern = match%rocq t with
  >   | {| ?x |} -> x
  >   | y -> y
  > EOF
  File "test.ml", line 3, characters 4-5:
  3 |   | y -> y
          ^
  Error: any expected
  [2]

Pattern variable that is not a valid OCaml identifier:

  $ ppx_check <<EOF
  > let invalid_ocaml_var = match%rocq t with
  >   | {| ?α |} -> assert false
  > EOF
  File "test.ml", line 2, characters 7-8:
  2 |   | {| ?α |} -> assert false
             ^
  Alert deprecated: ISO-Latin1 characters in identifiers
  File "test.ml", line 2, characters 8-9:
  2 |   | {| ?α |} -> assert false
              ^
  Error: Illegal character (\177)
  [2]

Pattern variable that is not lowercase:

  $ ppx_check <<EOF
  > let uppercase t = match%rocq t with
  >   | {| ?A |} -> assert false
  > EOF
  File "test.ml", line 2, characters 7-9:
  2 |   | {| ?A |} -> assert false
             ^^
  Error: This pattern variable is not a valid OCaml identifier
  [2]
