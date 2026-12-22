# tlx's default mode: 80 s and 11 GB on state projection that finds nothing

tlx 0.3.2's default mode on the smallest configuration of the corpus
(`m_wipe_on_destroy`: 31 distinct states, a violation at depth 4), one
worker, in the checkers' container on the laptop:

| Flags | Wall | Peak RSS | Outcome |
| --- | --- | --- | --- |
| (default) | 81–112 s | 11.4 GB | violation, 31 states, depth 4; "Optimizations: none applicable." |
| `-noautosymmetry` | 85 s | 11.7 GB | the same |
| `-noproject` | 1.6 s | 137 MB | the same |
| `-tlc` | 1.6 s | 141 MB | the same |

Almost all the time passes before "Starting...": the state projection
analysis of the default mode, on Quint's TLA+ (one record variable of
nested functions, a 305 KB module), which then applies no optimization.

Not yet reported upstream (tlaplus-x/tlx).
