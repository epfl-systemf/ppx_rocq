Compilation output of {%vernac|…|}.

Without interpolation:

  $ ppx <<EOF
  > let plain = {%vernac|Check nat.|}
  > EOF
  let plain =
    Ppx_rocq_runtime.Parsing.parse_vernac
      ~loc:(let open Loc in
              {
                fname = (InFile { dirpath = None; file = "test.ml" });
                line_nb = 1;
                line_nb_last = 1;
                bol_pos = 0;
                bol_pos_last = 0;
                bp = 21;
                ep = 31
              }) (String.concat "" ["Check nat."])

With interpolation:

  $ ppx <<EOF
  > let interpolated = {%vernac|Definition %{name} := 0.|}
  > EOF
  let interpolated =
    Ppx_rocq_runtime.Parsing.parse_vernac
      ~loc:(let open Loc in
              {
                fname = (InFile { dirpath = None; file = "test.ml" });
                line_nb = 1;
                line_nb_last = 1;
                bol_pos = 0;
                bol_pos_last = 0;
                bp = 28;
                ep = 52
              }) (String.concat "" ["Definition "; (name : string); " := 0."])
