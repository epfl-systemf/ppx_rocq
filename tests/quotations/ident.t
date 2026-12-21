Compilation output of {%ident|…|}.

Without interpolation:

  $ ppx <<EOF
  > let plain = {%ident|x|}
  > EOF
  let plain =
    Ppx_rocq_runtime.Parsing.parse_ident
      ~loc:(let open Loc in
              {
                fname = (InFile { dirpath = None; file = "test.ml" });
                line_nb = 1;
                line_nb_last = 1;
                bol_pos = 0;
                bol_pos_last = 0;
                bp = 20;
                ep = 21
              }) (String.concat "" ["x"])

With interpolation:

  $ ppx <<EOF
  > let interpolated = {%ident|x_%{n}|}
  > EOF
  let interpolated =
    Ppx_rocq_runtime.Parsing.parse_ident
      ~loc:(let open Loc in
              {
                fname = (InFile { dirpath = None; file = "test.ml" });
                line_nb = 1;
                line_nb_last = 1;
                bol_pos = 0;
                bol_pos_last = 0;
                bp = 27;
                ep = 33
              }) (String.concat "" ["x_"; (n : string)])
