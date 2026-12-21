Malformed goal-matching cases.

Hypothesis pattern that is not a string:

  $ ppx_check <<EOF
  > let hypothesis_not_a_string = match%rocq goal with
  >   | { h = 42 }, _ -> ()
  > EOF
  File "test.ml", line 2, characters 10-12:
  2 |   | { h = 42 }, _ -> ()
                ^^
  Error: string expected
  [2]

Hypothesis type that is not a string:

  $ ppx_check <<EOF
  > let type_not_a_string = match%rocq goal with
  >   | { h = {| ?x |} :: 42 }, _ -> ()
  > EOF
  File "test.ml", line 2, characters 22-24:
  2 |   | { h = {| ?x |} :: 42 }, _ -> ()
                            ^^
  Error: string expected
  [2]

Conclusion that is not a string:

  $ ppx_check <<EOF
  > let conclusion_not_a_string = match%rocq goal with
  >   | _, 42 -> ()
  > EOF
  File "test.ml", line 2, characters 7-9:
  2 |   | _, 42 -> ()
             ^^
  Error: string expected
  [2]

Guard:

  $ ppx_check <<EOF
  > let guard = match%rocq goal with
  >   | { h = _ }, _ when true -> h
  > EOF
  File "test.ml", lines 1-2, characters 12-31:
  1 | ............match%rocq goal with
  2 |   | { h = _ }, _ when true -> h
  Error: None expected
  [2]

Misspelled reverse:

  $ ppx_check <<EOF
  > let misspelled_reverse = match%rocq backwards goal with
  >   | _, _ -> ()
  > EOF
  File "test.ml", line 1, characters 36-45:
  1 | let misspelled_reverse = match%rocq backwards goal with
                                          ^^^^^^^^^
  Error: "reverse" expected
  [2]
