// -*- mode: Bluespec; -*-
// Types of the Oubliette model; see README.md and the design document
// "Oubliette: verified custody of secrets between calls".
module oubliette_types {
  /// Design: The core > Backings. `memfd_secret` (unmovable, zeroed by the
  /// kernel at process end, unmapped in a child) or the fallback private
  /// mapping (zeros in a child, frames kept after the process ends).
  type Backing = Secretmem | Fallback

  /// Model only: which variant of the design a configuration checks.
  /// NoMutation is the design; each other value reintroduces one bug that a
  /// review found, so that a check shows the model can catch it.
  type Mutation =
    | NoMutation
    | WipeOnDestroy        // destroy wipes at once, holders or not
    | EpochReuse           // a re-created slot gets its old epoch back
    | PlainFreshRelease    // a fresh write is marked filled whatever its verdict
    | NoAtfork             // fork copies the lock as it is
    | BlockingExitLock     // the exit handler waits on the lock instead of trying it
    | NoChildCheck         // a child's operations skip the generation check
    | ExportAfterDestroy   // export still succeeds on a destroyed, held slot
    | BytesGenerator       // a generator fills through a host byte string
    | UnlockedHeaders      // header updates use a snapshot taken without the lock
    | DoubleRelease        // a binding releases a slot it does not hold (twice)

  /// Design: The core > Slots and tokens. Free: on the free list. Empty: created,
  /// not filled. Filling: a fill or a fresh write in progress. Filled: usable.
  /// Dead: destroyed, holders remain. Wiping: epoch retired, wipe in progress.
  type SlotState = Free | Empty | Filling | Filled | Dead | Wiping

  /// Design: The core > Slots and tokens. A slot header: use count, state,
  /// epoch, the fresh writer if any. `creation` is a model-only ghost naming
  /// the occupant, so that a token reaching another occupant can be seen.
  type Header = {
    state: SlotState,
    holders: int,
    writer: int,
    epoch: int,
    creation: int,
  }

  /// Design: The core > Slots and tokens. A token: a slot and an epoch.
  /// `creation` is the model-only ghost of the occupant it was issued for.
  type Token = { slot: int, epoch: int, creation: int }

  /// Design: The C interface. The operations a thread runs inside the core,
  /// with the token they name.
  type Op =
    | OCreate
    | OAcquire(Token)
    | OAcquireFresh(Token)
    | ORelease(Token)
    | OReleaseFresh(Token)
    | ODestroy(Token)
    | OFillStart(Token)
    | OFillEnd(Token)
    | OExport(Token)
    | OWriteStart(Token)
    | OWriteEnd(Token)
    | OFree(int)

  /// Model only: where a thread is. A snapshot of the header travels with
  /// an operation in the UnlockedHeaders mutation.
  type Pc =
    | Idle
    | InCore({ op: Op, snap: Header })
    | Wipe({ slot: int, creation: int })
    | Fill({ tok: Token, written: bool })
    | Compute({ input: Token, output: Token, frame: int })
    | Writing({ tok: Token })
    | Exiting(int)
    | Done

  /// Design: The C interface. The status an operation returns.
  type Status =
    | Ok
    | Destroyed
    | Stale
    | IsEmpty
    | AlreadyFilled
    | Busy
    | Child
    | Closing
    | NoHolder
    | Exhausted
    | Lost
}
