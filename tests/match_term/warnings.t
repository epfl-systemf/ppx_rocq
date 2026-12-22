Warnings in pattern-matching on terms.

Unused variables:

  $ ppx_check <<EOF
  > let unused = match%rocq {| True |} with
  >   | {| ?x |} -> assert false
  > EOF
  File "test.ml", line 2, characters 7-9:
  2 |   | {| ?x |} -> assert false
             ^^
  Warning 26 [unused-var]: unused variable x.

Non-linear variables should not trigger this warning (#19):

  $ ppx_check <<EOF
  > let non_linear = match%rocq {| 1 + 1 |} with
  >   | {| ?x + ?x |} -> assert false
  > EOF

The warning should have the correct location with escaped characters (#33):

  $ ppx_check <<EOF
  > let escaped = match%rocq {| 1 + 1 |} with
  >   | "\x00 + ?x" -> assert false
  > EOF
  File "test.ml", line 2, characters 5-14:
  2 |   | "\x00 + ?x" -> assert false
           ^^^^^^^^^
  Warning 26 [unused-var]: unused variable x.

Unreachable cases should warn in match%lazy (#22):

  $ ppx_check <<EOF
  > let match_lazy_unreachable = match%lazy {| True |} with
  >   | _ -> assert false
  >   | _ -> assert false
  > EOF
  File "test.ml", line 3, characters 4-21:
  3 |   | _ -> assert false
          ^^^^^^^^^^^^^^^^^
  Warning 22 [preprocessor]: This case is unreachable; consider using match%rocq or match%multi

…but not in match%rocq or match%multi:

  $ ppx_check <<EOF
  > let match_rocq_unreachable = match%rocq {| True |} with
  >   | _ -> assert false
  >   | _ -> assert false
  > let match_multi_unreachable = match%multi {| True |} with
  >   | _ -> assert false
  >   | _ -> assert false
  > EOF
