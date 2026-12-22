// -*- mode: Bluespec; -*-
// Checked configurations of the Oubliette model; see README.md.
// One module per configuration, selected with --main. design_*: the design
// document as written (revision 179); fixed_*: with the fixes the model
// found; m_*: one mutant per known bug, on the fixed design, each expected
// to break the invariant named in spec/check.sh. FORKS and EXITS off focus
// a configuration on the core.

// The design's core alone (no fork, no exit): every invariant holds.
module design_core {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = NoMutation,
    FORKS = false, EXITS = false,
    USE_CHECK = true
  ).* from "./oubliette"
}

// The design as written, with fork: a pointer acquired before the fork is used in the child (finding F1): breaks childNoInheritedUse.
module design_fork {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = NoMutation,
    FORKS = true, EXITS = false,
    USE_CHECK = false
  ).* from "./oubliette"
}

// The design as written on memfd_secret, with fork and exit: breaks childNoInheritedUse (F1).
module design_secretmem {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Secretmem, MUTATION = NoMutation,
    FORKS = true, EXITS = true,
    USE_CHECK = false
  ).* from "./oubliette"
}

// The design as written on the fallback mapping, with fork and exit: breaks childNoInheritedUse (F1).
module design_fallback {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = NoMutation,
    FORKS = true, EXITS = true,
    USE_CHECK = false
  ).* from "./oubliette"
}

// The design with the scoped call that checks the generation (fix for F1), with fork: every invariant holds.
module fixed_fork {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = NoMutation,
    FORKS = true, EXITS = false,
    USE_CHECK = true
  ).* from "./oubliette"
}

// The fixed design on memfd_secret, with fork and exit: every invariant holds.
module fixed_secretmem {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Secretmem, MUTATION = NoMutation,
    FORKS = true, EXITS = true,
    USE_CHECK = true
  ).* from "./oubliette"
}

// The fixed design on the fallback mapping, with fork and exit: every invariant holds.
module fixed_fallback {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = NoMutation,
    FORKS = true, EXITS = true,
    USE_CHECK = true
  ).* from "./oubliette"
}

// Destroy wipes at once: breaks noWipeUnderHolder.
module m_wipe_on_destroy {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = WipeOnDestroy,
    FORKS = false, EXITS = false,
    USE_CHECK = true
  ).* from "./oubliette"
}

// A re-created slot gets its old epoch: breaks tokenReachesOwn.
module m_epoch_reuse {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = EpochReuse,
    FORKS = false, EXITS = false,
    USE_CHECK = true
  ).* from "./oubliette"
}

// A failed fresh write is marked filled: breaks filledNotZero.
module m_plain_fresh_release {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = PlainFreshRelease,
    FORKS = false, EXITS = false,
    USE_CHECK = true
  ).* from "./oubliette"
}

// The child inherits a held lock: breaks lockOwnerLive.
module m_no_atfork {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = NoAtfork,
    FORKS = true, EXITS = false,
    USE_CHECK = true
  ).* from "./oubliette"
}

// Exit from a signal handler waits on its own lock: breaks lockOwnerLive.
module m_blocking_exit_lock {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = BlockingExitLock,
    FORKS = false, EXITS = true,
    USE_CHECK = true
  ).* from "./oubliette"
}

// The core skips the generation check in a child: breaks childNoInheritedUse.
module m_no_child_check {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = NoChildCheck,
    FORKS = true, EXITS = false,
    USE_CHECK = true
  ).* from "./oubliette"
}

// Export succeeds after destroy: breaks noExportAfterDestroy.
module m_export_after_destroy {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = ExportAfterDestroy,
    FORKS = false, EXITS = false,
    USE_CHECK = true
  ).* from "./oubliette"
}

// A generator fills through a host string: breaks confinement.
module m_bytes_generator {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = BytesGenerator,
    FORKS = false, EXITS = false,
    USE_CHECK = true
  ).* from "./oubliette"
}

// Header updates on a snapshot without the lock: breaks noWipeUnderHolder (safetyButLock).
module m_unlocked_headers {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = UnlockedHeaders,
    FORKS = false, EXITS = false,
    USE_CHECK = true
  ).* from "./oubliette"
}

// A binding releases a slot it does not hold: breaks noReleaseUnderflow, then noWipeUnderHolder.
module m_double_release {
  import oubliette_types.* from "./oubliette_types"
  import oubliette(
    NUM_SLOTS = 2, NUM_THREADS = 2, MAX_SECRETS = 3, MAX_CREATIONS = 3,
    MAX_TRYLOCK = 2, BACKING = Fallback, MUTATION = DoubleRelease,
    FORKS = false, EXITS = false,
    USE_CHECK = true
  ).* from "./oubliette"
}
