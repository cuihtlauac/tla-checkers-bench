# TLA-ts rejects a RECURSIVE operator with an operator parameter

TLA-ts 0.0.23 (npm `tla`) refuses every module of the corpus: Quint's TLA+
extends Apalache's `Apalache.tla`, which declares `ApaFoldSet`,
`ApaFoldSeqLeft` and `Repeat` as `RECURSIVE` operators whose first parameter
is an operator. TLA-ts reports, for each:

    Definition of ApaFoldSet has different arity than its RECURSIVE declaration.

`Fold.tla` reduces it to one such operator. TLC 1.8.0 (SANY) accepts it and
finds no error; TLA-ts gives the same arity error and stops ("Parsing or
semantic analysis failed").

    java -cp tla2tools.jar tlc2.TLC -workers 1 Fold.tla   # No error has been found
    tla -workers 1 Fold.tla                                # Definition of Fold has different arity ...

Not yet reported upstream (aidenybai/tla-ts).
