# Diodor rejects ApaFoldSet: level analysis exceeds its call depth limit

Diodor 0.2.0 (main at 9c6007a) refuses the three configurations whose
module calls `ApaFoldSet`, the TLA+ form of a Quint `fold` (Oubliette's
`noReleaseUnderflow` counts holders with `THREAD_IDS.fold`):
`design_core`, `m_double_release`, `m_unlocked_headers`.

    Error: unsupported: Apalache:142:21: computational level analysis exceeded the operator call depth limit

Line 142 of Apalache's `Apalache.tla` is the recursive call of
`ApaFoldSet`, a `RECURSIVE` operator with an operator parameter.
`../tla-ts-recursive-operator-parameter/Fold.tla`, one such operator,
gives the same error (`Fold:8:17`) on Diodor, while TLC 1.8.0, tlx, warpspec,
everystate and Manyan check it ("No error has been found").

(tla-mc refuses `Fold.tla` too, with another message: "Op recurses; only
top-level RECURSIVE operators are supported"; it accepts the corpus's
`ApaFoldSet`, so that refusal does not concern the corpus.)

Not yet reported upstream (enode/diodor).
