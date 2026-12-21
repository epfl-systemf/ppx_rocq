Compilation output of {%qualid|…|}.

Without interpolation:

  $ ppx <<EOF
  > let plain = {%qualid|Nat.add|}
  > EOF
  let plain =
    Ppx_rocq_runtime.Parsing.parse_qualid
      ~loc:(let open Loc in
              {
                fname = (InFile { dirpath = None; file = "test.ml" });
                line_nb = 1;
                line_nb_last = 1;
                bol_pos = 0;
                bol_pos_last = 0;
                bp = 21;
                ep = 28
              }) (String.concat "" ["Nat.add"])

With interpolation:

  $ ppx <<EOF
  > let interpolated = {%qualid|%{m}.add|}
  > EOF
  let interpolated =
    Ppx_rocq_runtime.Parsing.parse_qualid
      ~loc:(let open Loc in
              {
                fname = (InFile { dirpath = None; file = "test.ml" });
                line_nb = 1;
                line_nb_last = 1;
                bol_pos = 0;
                bol_pos_last = 0;
                bp = 28;
                ep = 36
              }) (String.concat "" [(m : string); ".add"])
