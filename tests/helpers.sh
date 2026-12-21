# Test helpers.
ppx () {
  cat > test.ml
  ppx_rocq test.ml
}

ppx_check () {
  cat > test.ml
  ocamlfind ocamlc -package ppx_rocq.runtime -ppx "ppx_rocq --as-ppx" -stop-after typing -thread -c test.ml
}
