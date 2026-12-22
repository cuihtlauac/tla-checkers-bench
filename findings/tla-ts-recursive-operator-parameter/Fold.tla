---- MODULE Fold ----
\* A RECURSIVE operator whose first parameter is an operator, as Apalache.tla
\* declares ApaFoldSet, ApaFoldSeqLeft and Repeat. SANY accepts it.
EXTENDS Naturals
RECURSIVE Fold(_, _, _)
Fold(Op(_, _), v, S) ==
  IF S = {} THEN v
  ELSE LET x == CHOOSE y \in S : TRUE IN Fold(Op, Op(v, x), S \ {x})
Add(a, b) == a + b
VARIABLE n
Init == n = Fold(Add, 0, {1, 2, 3})
Next == UNCHANGED n
Inv == n = 6
====
