(lang dune 3.12)

(name whatwelost)

(generate_opam_files true)

(package
 (name whatwelost)
 (synopsis "OCaml digital human agent built from conversation and description data")
 (description
  "A retrieval-based OCaml agent that reconstructs a digital human persona from memories, descriptions, and dialogue.")
 (depends
  ocaml
  dune
  cmdliner
  yojson))
