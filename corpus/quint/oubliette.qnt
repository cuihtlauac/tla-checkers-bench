// -*- mode: Bluespec; -*-
// The Oubliette core and its environment, as the design document describes
// them ("Oubliette: verified custody of secrets between calls", revision 179).
// Every definition cites the section it models ("Design: ...") or says what
// the model adds ("Model only: ..."). See README.md.
module oubliette {
  import oubliette_types.* from "./oubliette_types"

  /// Model only: number of slots in the arena.
  const NUM_SLOTS: int
  /// Model only: number of threads in the parent process.
  const NUM_THREADS: int
  /// Model only: bound on the abstract secrets drawn (ids 1..MAX_SECRETS).
  const MAX_SECRETS: int
  /// Model only: bound on slot creations (and so on epochs).
  const MAX_CREATIONS: int
  /// Design: The core > Erasure. Attempts of the exit handler's bounded trylock.
  const MAX_TRYLOCK: int
  /// Design: The core > Backings.
  const BACKING: Backing
  /// Model only: the design (NoMutation) or one reintroduced bug.
  const MUTATION: Mutation
  /// Model only: whether the environment may fork (false focuses a
  /// configuration on the core).
  const FORKS: bool
  /// Model only: whether the environment may exit (false focuses a
  /// configuration on the core).
  const EXITS: bool
  /// Model only: a candidate fix, not in the design yet. A consumer is called
  /// through a scoped call (ob_with) that checks the generation right before
  /// the call, so a pointer acquired before a fork is never used in the
  /// child. Without it (the design as written), it can be.
  const USE_CHECK: bool

  /// Model only: process 0 is the parent, process 1 a forked child.
  pure val PROCS = Set(0, 1)

  /// Model only: the processes that may take steps (the child only in
  /// configurations that fork).
  pure val ACTIVE = if (FORKS) Set(0, 1) else Set(0)

  /// Model only: where nothing can observe the lock between entering and
  /// committing (no fork, no exit, headers under the lock), an operation is
  /// one step; this halves the depth of a bounded check without changing
  /// what it can reach.
  pure val ATOMIC = not(FORKS) and not(EXITS) and MUTATION != UnlockedHeaders
  /// Model only: slot indices.
  pure val SLOT_IDS = 0.to(NUM_SLOTS - 1)
  /// Model only: thread ids, shared by parent and child.
  pure val THREAD_IDS = 0.to(NUM_THREADS - 1)

  /// Model only: a free header, never valid for any token.
  pure val FREE_HEADER: Header =
    { state: Free, holders: 0, writer: -1, epoch: 0, creation: -1 }

  /// Model only: a token no slot ever matches (epochs start at 1); it keeps
  /// the set of known tokens non-empty and stands for a forged one.
  pure val NO_TOKEN: Token = { slot: 0, epoch: 0, creation: -1 }

  /// Model only: the whole state, one record so that a step rewrites only
  /// what it changes. Maps keyed by process, then by slot or thread.
  type St = {
    hdr: int -> (int -> Header),
    mem: int -> (int -> int),
    pc: int -> (int -> Pc),
    holds: int -> (int -> Set[int]),
    lock: int -> int,
    epochs: int -> int,
    tokens: int -> Set[Token],
    alive: int -> Set[int],
    armed: int -> bool,
    closing: int -> bool,
    ended: int -> bool,
    verdict: int -> (int -> bool),  // per process, per output slot
    trylocks: int -> int,
    lastOk: bool,
    nextSecret: int,
    nextCreation: int,
    exports: Set[int],
    sent: Set[int],
    heap: Set[int],
    erased: Set[int],
    residue: Set[int],
    reported: Set[int],
    exitFailed: bool,
    bad: Set[str],
  }

  /// Model only: the state.
  var s: St

  // ---------------------------------------------------------------- helpers

  /// Model only: m[p][k] := v.
  pure def upd(m: int -> (int -> a), p: int, k: int, v: a): int -> (int -> a) =
    m.set(p, m.get(p).set(k, v))

  /// Model only: the header of a slot in a process.
  def h(st: St, p: int, sl: int): Header = st.hdr.get(p).get(sl)

  /// Model only: a fresh abstract secret is still available.
  def canDraw(st: St): bool = st.nextSecret <= MAX_SECRETS

  /// Model only: a bad event, named after the invariant it breaks.
  pure def flag(st: St, cond: bool, name: str): St =
    if (cond) { ...st, bad: st.bad.union(Set(name)) } else st

  /// Design: The core > Slots and tokens. A token is Ok when its epoch is the
  /// slot's and the slot is live, Destroyed when the slot is dead, Stale
  /// otherwise (its epoch was retired, or never issued).
  pure def tokState(hd: Header, tok: Token): Status =
    if (hd.epoch != tok.epoch or hd.state == Free or hd.state == Wiping) Stale
    else if (hd.state == Dead) Destroyed
    else Ok

  /// Model only: an operation reached the slot through `tok`; if the slot
  /// holds another occupant than the one `tok` was issued for, the token
  /// crossed to it (tokenReachesOwn).
  pure def crossed(st: St, hd: Header, tok: Token): St =
    flag(st, tok.creation >= 0 and tok.creation != hd.creation, "crossedToken")

  /// Model only: set a thread's pc and whether its operation succeeded (the
  /// status itself is not kept: it would multiply the states for nothing).
  pure def go(st: St, p: int, t: int, nextPc: Pc, out: Status): St =
    { ...st, pc: upd(st.pc, p, t, nextPc), lastOk: out == Ok }

  /// Design: The core > Slots and tokens. Write a header back; outside the
  /// lock (UnlockedHeaders), flag it (headerUnderLock).
  pure def writeHdr(st: St, p: int, sl: int, nh: Header, t: int): St =
    flag({ ...st, hdr: upd(st.hdr, p, sl, nh) },
         MUTATION == UnlockedHeaders, "unlockedUpdate")

  /// Design: The core > Slots and tokens. Release the lock (when the design
  /// takes it).
  pure def unlock(st: St, p: int): St =
    if (MUTATION == UnlockedHeaders) st else { ...st, lock: st.lock.set(p, -1) }

  /// Model only: the ground truth of who uses a slot: a thread that acquired
  /// it, or its writer (the use count is what the core believes).
  def inUse(st: St, p: int, sl: int): bool = or {
    THREAD_IDS.exists(u => st.holds.get(p).get(u).contains(sl)),
    h(st, p, sl).writer != -1,
  }

  /// Model only: unlock, in method-call form.
  pure def unlockIn(st: St, p: int): St = unlock(st, p)

  /// Model only: the secrets a process's live memory holds (0: zeros, -1: unmapped).
  def memSecrets(st: St, p: int): Set[int] =
    SLOT_IDS.map(sl => st.mem.get(p).get(sl)).filter(x => x > 0)

  /// Model only: the secrets in the frames of a process's computing threads.
  def frameSecrets(st: St, p: int): Set[int] =
    THREAD_IDS.filter(t => st.alive.get(p).contains(t)).map(t =>
      match st.pc.get(p).get(t) {
        | Compute(c) => c.frame
        | _ => 0
      }).filter(x => x > 0)

  /// Design: The core > Erasure. A process ends: on memfd_secret the kernel
  /// zeroes every page; on the fallback the frames keep their bytes.
  pure def endProcess(st: St, p: int): St = {
    val left = SLOT_IDS.map(sl => st.mem.get(p).get(sl)).filter(x => x > 0)
    val frames = THREAD_IDS.filter(t => st.alive.get(p).contains(t)).map(t =>
      match st.pc.get(p).get(t) { | Compute(c) => c.frame | _ => 0 }).filter(x => x > 0)
    val gone = { ...st,
      alive: st.alive.set(p, Set()),
      ended: st.ended.set(p, true),
      pc: st.pc.set(p, THREAD_IDS.mapBy(t => Done)),
      mem: st.mem.set(p, SLOT_IDS.mapBy(sl => 0)),
    }
    if (BACKING == Secretmem) { ...gone, erased: gone.erased.union(left) }
    else { ...gone, residue: gone.residue.union(left).union(frames) }
  }

  // ------------------------------------------------------------------- init

  /// Model only: the parent process with every slot free; no child yet.
  action init = s' = {
    hdr: PROCS.mapBy(p => SLOT_IDS.mapBy(sl => FREE_HEADER)),
    mem: PROCS.mapBy(p => SLOT_IDS.mapBy(sl => 0)),
    pc: PROCS.mapBy(p => THREAD_IDS.mapBy(t => if (p == 0) Idle else Done)),
    holds: PROCS.mapBy(p => THREAD_IDS.mapBy(t => Set())),
    lock: PROCS.mapBy(p => -1),
    epochs: PROCS.mapBy(p => 1),
    tokens: PROCS.mapBy(p => Set(NO_TOKEN)),
    alive: PROCS.mapBy(p => if (p == 0) THREAD_IDS else Set()),
    armed: PROCS.mapBy(p => p == 0),
    closing: PROCS.mapBy(p => false),
    ended: PROCS.mapBy(p => false),
    verdict: PROCS.mapBy(p => SLOT_IDS.mapBy(sl => false)),
    trylocks: PROCS.mapBy(p => 0),
    lastOk: true,
    nextSecret: 1,
    nextCreation: 0,
    exports: Set(),
    sent: Set(),
    heap: Set(),
    erased: Set(),
    residue: Set(),
    reported: Set(),
    exitFailed: false,
    bad: Set(),
  }

  // ------------------------------------------------- entering the core

  /// Model only: the slot an operation names.
  pure def opSlot(op: Op): int = match op {
    | OCreate => 0
    | OAcquire(k) => k.slot
    | OAcquireFresh(k) => k.slot
    | ORelease(k) => k.slot
    | OReleaseFresh(k) => k.slot
    | ODestroy(k) => k.slot
    | OFillStart(k) => k.slot
    | OFillEnd(k) => k.slot
    | OExport(k) => k.slot
    | OWriteStart(k) => k.slot
    | OWriteEnd(k) => k.slot
    | OFree(sl) => sl
  }

  /// Design: The core > Fork; Slots and tokens. A thread enters the core.
  /// The generation page is read before the lock: in a child not yet
  /// re-armed, the operation fails with Child and takes no lock. Otherwise
  /// the thread takes the lock (UnlockedHeaders: takes a snapshot instead).
  action enter(p: int, t: int, op: Op): bool = {
   nondet sl = SLOT_IDS.oneOf()
   all {
    s.alive.get(p).contains(t),
    not(s.ended.get(p)),
    if (not(s.armed.get(p)) and MUTATION != NoChildCheck)
      s' = go(s, p, t, s.pc.get(p).get(t), Child)
    else if (ATOMIC) all {
      s.lock.get(p) == -1,
      op != OCreate or (s.nextCreation < MAX_CREATIONS and h(s, p, sl).state == Free),
      s' = commitOp({ ...s, lock: s.lock.set(p, t) }, p, t, op, h(s, p, opSlot(op)), sl)
             .unlockIn(p),
    }
    else if (MUTATION == UnlockedHeaders)
      s' = go(s, p, t, InCore({ op: op, snap: h(s, p, opSlot(op)) }), Ok)
    else all {
      s.lock.get(p) == -1,
      s' = { ...go(s, p, t, InCore({ op: op, snap: h(s, p, opSlot(op)) }), Ok),
             lock: s.lock.set(p, t) },
    },
   }
  }

  /// Model only: start an operation from Idle with a known (possibly stale) token.
  action startOp(p: int, t: int): bool = {
    nondet tok = s.tokens.get(p).oneOf()
    nondet kind = 0.to(7).oneOf()
    all {
      s.pc.get(p).get(t) == Idle,
      val op =
        if (kind == 0) OCreate
        else if (kind == 1) OAcquire(tok)
        else if (kind == 2) OAcquireFresh(tok)
        else if (kind == 3) ORelease(tok)
        else if (kind == 4) ODestroy(tok)
        else if (kind == 5) OFillStart(tok)
        else if (kind == 6) OExport(tok)
        else OWriteStart(tok)
      enter(p, t, op),
    }
  }

  // --------------------------------------------- committing under the lock

  /// Design: The core > Slots and tokens. Create: a free slot becomes empty
  /// with a fresh epoch from the process-wide counter (EpochReuse: the
  /// slot's own fixed epoch).
  pure def doCreate(st: St, p: int, t: int, sl: int): St = {
    val e = if (MUTATION == EpochReuse) sl + 1 else st.epochs.get(p)
    val c = st.nextCreation
    val nh = { state: Empty, holders: 0, writer: -1, epoch: e, creation: c }
    val st1 = writeHdr(st, p, sl, nh, t)
    go({ ...st1,
         epochs: st1.epochs.set(p, st1.epochs.get(p) + 1),
         nextCreation: c + 1,
         tokens: st1.tokens.set(p, st1.tokens.get(p).union(Set({ slot: sl, epoch: e, creation: c }))),
       }, p, t, Idle, Ok)
  }

  /// Design: The core > Slots and tokens. The operation that finds a dead
  /// slot without holder retires its epoch and becomes the wiper.
  pure def toWiper(st: St, p: int, t: int, sl: int, hd: Header): St = {
    val st1 = writeHdr(st, p, sl, { ...hd, state: Wiping, holders: 0, writer: -1 }, t)
    go(st1, p, t, Wipe({ slot: sl, creation: hd.creation }), Ok)
  }

  /// Design: The core > Slots and tokens; Erasure. Acquire a filled slot.
  pure def doAcquire(st: St, p: int, t: int, tok: Token, hd: Header): St = {
    val sl = tok.slot
    val ts = tokState(hd, tok)
    if (st.closing.get(p)) go(st, p, t, Idle, Closing)
    else if (ts != Ok) go(st, p, t, Idle, ts)
    else if (hd.state != Filled) go(st, p, t, Idle, IsEmpty)
    else if (st.holds.get(p).get(t).contains(sl)) go(st, p, t, Idle, Busy)
    else {
      val st1 = crossed(st, h(st, p, sl), tok)
      val st2 = writeHdr(st1, p, sl, { ...hd, holders: hd.holders + 1 }, t)
      val st3 = flag(st2, h(st, p, sl).state != Filled, "emptyUsed")
      go({ ...st3, holds: upd(st3.holds, p, t, st3.holds.get(p).get(t).union(Set(sl))) },
         p, t, Idle, Ok)
    }
  }

  /// Design: The core > Filling a slot. Become the one fresh writer of an
  /// empty slot (ob_acquire_fresh), or start a fill (kernel, callback, read).
  pure def doStartWrite(st: St, p: int, t: int, tok: Token, hd: Header, nextPc: Pc): St = {
    val sl = tok.slot
    val ts = tokState(hd, tok)
    if (st.closing.get(p)) go(st, p, t, Idle, Closing)
    else if (ts != Ok) go(st, p, t, Idle, ts)
    else if (hd.state == Filled) go(st, p, t, Idle, AlreadyFilled)
    else if (hd.state != Empty or hd.writer != -1) go(st, p, t, Idle, Busy)
    else {
      val st1 = crossed(st, h(st, p, sl), tok)
      val st2 = { ...st1, verdict: upd(st1.verdict, p, sl, false) }
      go(writeHdr(st2, p, sl, { ...hd, state: Filling, writer: t }, t), p, t, nextPc, Ok)
    }
  }

  /// Design: The core > Slots and tokens. Release: a release with no holder
  /// fails; the last release of a dead slot makes the releaser the wiper.
  pure def doRelease(st: St, p: int, t: int, tok: Token, hd: Header): St = {
    val sl = tok.slot
    if (tokState(hd, tok) == Stale) go(st, p, t, Idle, Stale)
    else if (not(st.holds.get(p).get(t).contains(sl)) and MUTATION != DoubleRelease)
      go(st, p, t, Idle, NoHolder)
    else if (hd.holders == 0) go(st, p, t, Idle, NoHolder)
    else {
      val n = hd.holders - 1
      val st1 = flag(crossed(st, h(st, p, sl), tok), n < 0, "underflow")
      val st2 = { ...st1, holds: upd(st1.holds, p, t, st1.holds.get(p).get(t).exclude(Set(sl))) }
      if (hd.state == Dead and n == 0 and hd.writer == -1) toWiper(st2, p, t, sl, { ...hd, holders: 0 })
      else go(writeHdr(st2, p, sl, { ...hd, holders: n }, t), p, t, Idle, Ok)
    }
  }

  /// Design: The core > Filling a slot. End a fresh write with the consumer's
  /// verdict (PlainFreshRelease: filled whatever the verdict), or end a fill.
  pure def doEndWrite(st: St, p: int, t: int, tok: Token, hd: Header, success: bool): St = {
    val sl = tok.slot
    if (tokState(hd, tok) == Stale) go(st, p, t, Idle, Stale)
    else if (hd.writer != t) go(st, p, t, Idle, NoHolder)
    else if (hd.state == Dead)
      // destroyed during the write: it ends in a wipe
      if (hd.holders == 0) toWiper(st, p, t, sl, { ...hd, writer: -1 })
      else go(writeHdr(st, p, sl, { ...hd, writer: -1 }, t), p, t, Idle, Destroyed)
    else if (success) {
      val st1 = flag(st, h(st, p, sl).state == Filled, "filledTwice")
      go(writeHdr(st1, p, sl, { ...hd, state: Filled, writer: -1 }, t), p, t, Idle, Ok)
    } else {
      // the consumer failed: wipe and leave the slot empty
      val st1 = { ...st, mem: upd(st.mem, p, sl, 0) }
      go(writeHdr(st1, p, sl, { ...hd, state: Empty, writer: -1 }, t), p, t, Idle, Ok)
    }
  }

  /// Design: The core > Slots and tokens. Destroy: idempotent; marks the slot
  /// dead; with no holder, the destroy itself is the wiper (WipeOnDestroy:
  /// wipes at once, holders or not).
  pure def doDestroy(st: St, p: int, t: int, tok: Token, hd: Header): St = {
    val sl = tok.slot
    val ts = tokState(hd, tok)
    if (ts == Stale) go(st, p, t, Idle, Stale)
    else if (ts == Destroyed) go(st, p, t, Idle, Ok)
    else if (MUTATION == WipeOnDestroy) {
      val cur = h(st, p, sl)
      val st1 = flag(crossed(st, cur, tok), inUse(st, p, sl), "wipedUnderHolder")
      val m = st1.mem.get(p).get(sl)
      val st2 = { ...st1, mem: upd(st1.mem, p, sl, 0),
                  erased: if (m > 0) st1.erased.union(Set(m)) else st1.erased }
      go(writeHdr(st2, p, sl, { ...FREE_HEADER, epoch: hd.epoch }, t), p, t, Idle, Ok)
    } else {
      val st1 = crossed(st, h(st, p, sl), tok)
      if (hd.holders == 0 and hd.writer == -1) toWiper(st1, p, t, sl, hd)
      else go(writeHdr(st1, p, sl, { ...hd, state: Dead }, t), p, t, Idle, Ok)
    }
  }

  /// Design: The core > Exports and files. Export copies a filled secret
  /// into the caller's buffer and fails after destroy (ExportAfterDestroy:
  /// still succeeds while holders remain).
  pure def doExport(st: St, p: int, t: int, tok: Token, hd: Header): St = {
    val sl = tok.slot
    val ts = tokState(hd, tok)
    val m = st.mem.get(p).get(sl)
    if (ts == Ok and hd.state == Filled)
      go(crossed({ ...st, exports: st.exports.union(Set(m)) }, h(st, p, sl), tok), p, t, Idle, Ok)
    else if (ts == Destroyed and MUTATION == ExportAfterDestroy and hd.holders > 0)
      go(flag({ ...st, exports: st.exports.union(Set(m)) }, true, "exportDead"), p, t, Idle, Ok)
    else go(st, p, t, Idle, if (ts == Ok) IsEmpty else ts)
  }

  /// Design: The core > Slots and tokens. A wiped slot returns to the free list.
  pure def doFree(st: St, p: int, t: int, sl: int, hd: Header): St =
    go(writeHdr(st, p, sl, { ...hd, state: Free, holders: 0, writer: -1 }, t), p, t, Idle, Ok)

  // ----------------------------------------------------- pc accessors

  /// Model only: what a thread's pc holds, with defaults, so that actions
  /// can guard on the pc and read it without a match that updates the state.
  pure def isInCore(x: Pc): bool = match x { | InCore(_) => true | _ => false }
  /// Model only: see isInCore.
  pure def coreOf(x: Pc): { op: Op, snap: Header } =
    match x { | InCore(c) => c | _ => { op: OFree(0), snap: FREE_HEADER } }
  /// Model only: see isInCore.
  pure def isWipe(x: Pc): bool = match x { | Wipe(_) => true | _ => false }
  /// Model only: see isInCore.
  pure def wipeOf(x: Pc): { slot: int, creation: int } =
    match x { | Wipe(w) => w | _ => { slot: 0, creation: -3 } }
  /// Model only: see isInCore.
  pure def isFill(x: Pc): bool = match x { | Fill(_) => true | _ => false }
  /// Model only: see isInCore.
  pure def fillOf(x: Pc): { tok: Token, written: bool } =
    match x { | Fill(f) => f | _ => { tok: NO_TOKEN, written: false } }
  /// Model only: see isInCore.
  pure def isCompute(x: Pc): bool = match x { | Compute(_) => true | _ => false }
  /// Model only: see isInCore.
  pure def computeOf(x: Pc): { input: Token, output: Token, frame: int } =
    match x { | Compute(c) => c | _ => { input: NO_TOKEN, output: NO_TOKEN, frame: 0 } }
  /// Model only: see isInCore.
  pure def isWriting(x: Pc): bool = match x { | Writing(_) => true | _ => false }
  /// Model only: see isInCore.
  pure def writingOf(x: Pc): Token = match x { | Writing(w) => w.tok | _ => NO_TOKEN }
  /// Model only: see isInCore.
  pure def isExiting(x: Pc): bool = match x { | Exiting(_) => true | _ => false }
  /// Model only: see isInCore.
  pure def exitingOf(x: Pc): int = match x { | Exiting(k) => k | _ => -1 }

  /// Design: The core > Slots and tokens. The state after committing an
  /// operation on header `hd`, before the lock is released.
  def commitOp(st: St, p: int, t: int, op: Op, hd: Header, sl: int): St = match op {
    | OCreate => doCreate(st, p, t, sl)
    | OAcquire(k) => doAcquire(st, p, t, k, hd)
    | OAcquireFresh(k) => doStartWrite(st, p, t, k, hd, Idle)
    | OFillStart(k) => doStartWrite(st, p, t, k, hd, Fill({ tok: k, written: false }))
    | ORelease(k) => doRelease(st, p, t, k, hd)
    | OWriteEnd(k) => doRelease(st, p, t, k, hd)
    | OReleaseFresh(k) => doEndWrite(st, p, t, k, hd,
                            MUTATION == PlainFreshRelease or st.verdict.get(p).get(k.slot))
    | OFillEnd(k) => doEndWrite(st, p, t, k, hd, st.mem.get(p).get(k.slot) > 0)
    | ODestroy(k) => doDestroy(st, p, t, k, hd)
    | OExport(k) => doExport(st, p, t, k, hd)
    | OWriteStart(k) => {
        // like an acquire, then the thread writes
        val st1 = doAcquire(st, p, t, k, hd)
        if (st1.lastOk) go(st1, p, t, Writing({ tok: k }), Ok) else st1
      }
    | OFree(x) => doFree(st, p, t, x, hd)
  }

  /// Design: The core > Slots and tokens. Commit the operation a thread
  /// entered with: under the lock, on the current header (UnlockedHeaders:
  /// on the snapshot taken when entering), then release the lock. A create
  /// takes a free slot.
  action commit(p: int, t: int): bool = {
    nondet sl = SLOT_IDS.oneOf()
    val x = s.pc.get(p).get(t)
    val c = coreOf(x)
    val hd = if (MUTATION == UnlockedHeaders) c.snap else h(s, p, opSlot(c.op))
    all {
      s.alive.get(p).contains(t),
      not(s.ended.get(p)),
      isInCore(x),
      MUTATION == UnlockedHeaders or s.lock.get(p) == t,
      c.op != OCreate or (s.nextCreation < MAX_CREATIONS and h(s, p, sl).state == Free),
      val st1 = commitOp(s, p, t, c.op, hd, sl)
      s' = unlock(flag(st1, not(s.armed.get(p)) and st1.lastOk,
                       "childInherited"), p),
    }
  }

  // ----------------------------------------------- work outside the lock

  /// Design: The core > Erasure. The wiper wipes the slot outside the lock,
  /// then takes the lock again to free it. No holder may remain
  /// (noWipeUnderHolder) and the slot must still hold the occupant whose
  /// epoch it retired (tokenReachesOwn). Creation -2 marks a done wipe.
  action wipe(p: int, t: int): bool = {
    val w = wipeOf(s.pc.get(p).get(t))
    val cur = h(s, p, w.slot)
    val m = s.mem.get(p).get(w.slot)
    all {
      s.alive.get(p).contains(t),
      not(s.ended.get(p)),
      isWipe(s.pc.get(p).get(t)),
      w.creation != -2,
      val st1 = flag(flag(s, inUse(s, p, w.slot), "wipedUnderHolder"),
                     cur.creation != w.creation, "crossedToken")
      s' = go({ ...st1, mem: upd(st1.mem, p, w.slot, 0),
                erased: if (m > 0) st1.erased.union(Set(m)) else st1.erased },
              p, t, Wipe({ slot: w.slot, creation: -2 }), Ok),
    }
  }

  /// Design: The core > Slots and tokens. After its wipe, the wiper frees the
  /// slot under the lock.
  action freeAfterWipe(p: int, t: int): bool = {
    val w = wipeOf(s.pc.get(p).get(t))
    all { isWipe(s.pc.get(p).get(t)), w.creation == -2, enter(p, t, OFree(w.slot)) }
  }

  /// Design: The core > Filling a slot. A fill writes every byte of the slot
  /// (a fresh secret) or fails (zeros). BytesGenerator: the generator built
  /// the secret in a host byte string first, which stays on the heap.
  action fillWriteWith(p: int, t: int, success: bool): bool = {
    val f = fillOf(s.pc.get(p).get(t))
    val sec = s.nextSecret
    val st1 = if (success) { ...s, mem: upd(s.mem, p, f.tok.slot, sec), nextSecret: sec + 1 } else s
    val st2 = if (success and MUTATION == BytesGenerator) { ...st1, heap: st1.heap.union(Set(sec)) } else st1
    all {
      s.alive.get(p).contains(t),
      not(s.ended.get(p)),
      isFill(s.pc.get(p).get(t)),
      not(f.written),
      not(success) or canDraw(s),
      s' = go(st2, p, t, Fill({ tok: f.tok, written: true }), Ok),
    }
  }

  /// Model only: a fill whose outcome the model chooses.
  action fillWrite(p: int, t: int): bool = {
    nondet success = Set(true, false).oneOf()
    fillWriteWith(p, t, success)
  }

  /// Design: The core > Filling a slot. After writing, the filler ends the
  /// fill under the lock.
  action fillEnd(p: int, t: int): bool = {
    val f = fillOf(s.pc.get(p).get(t))
    all { isFill(s.pc.get(p).get(t)), f.written, enter(p, t, OFillEnd(f.tok)) }
  }

  /// Design: Consumers. A consumer computes on a slot it holds and writes its
  /// secret output into a slot it is the fresh writer of. A child must not
  /// compute on an inherited slot (childNoInheritedUse).
  action consumerStart(p: int, t: int): bool = {
    nondet i = SLOT_IDS.oneOf()
    nondet o = SLOT_IDS.oneOf()
    val hi = h(s, p, i)
    val ho = h(s, p, o)
    all {
      s.alive.get(p).contains(t),
      not(s.ended.get(p)),
      s.pc.get(p).get(t) == Idle,
      USE_CHECK implies s.armed.get(p),
      s.holds.get(p).get(t).contains(i),
      ho.writer == t,
      ho.state == Filling,
      i != o,
      s' = go(flag(s, not(s.armed.get(p)), "childInherited"), p, t,
              Compute({ input: { slot: i, epoch: hi.epoch, creation: hi.creation },
                        output: { slot: o, epoch: ho.epoch, creation: ho.creation },
                        frame: s.mem.get(p).get(i) }), Ok),
    }
  }

  /// Design: Consumers. The consumer succeeds (a fresh secret output) or
  /// fails (it writes zeros, as libjade does), then erases its stack.
  action consumerFinishWith(p: int, t: int, success: bool): bool = {
    val c = computeOf(s.pc.get(p).get(t))
    val sec = s.nextSecret
    val st1 = if (success) { ...s, mem: upd(s.mem, p, c.output.slot, sec), nextSecret: sec + 1 }
              else { ...s, mem: upd(s.mem, p, c.output.slot, 0) }
    all {
      s.alive.get(p).contains(t),
      not(s.ended.get(p)),
      isCompute(s.pc.get(p).get(t)),
      not(success) or canDraw(s),
      s' = go({ ...st1, verdict: upd(st1.verdict, p, c.output.slot, success) }, p, t, Idle, Ok),
    }
  }

  /// Model only: a computation whose outcome the model chooses.
  action consumerFinish(p: int, t: int): bool = {
    nondet success = Set(true, false).oneOf()
    consumerFinishWith(p, t, success)
  }

  /// Design: The core > Filling a slot. The consumer's binding releases the
  /// fresh slot with the verdict.
  action releaseFresh(p: int, t: int): bool = {
    nondet sl = SLOT_IDS.oneOf()
    val hd = h(s, p, sl)
    all {
      s.pc.get(p).get(t) == Idle,
      hd.writer == t,
      hd.state == Filling,
      enter(p, t, OReleaseFresh({ slot: sl, epoch: hd.epoch, creation: hd.creation })),
    }
  }

  /// Design: The core > Exports and files. ob_write sends the slot's bytes in
  /// transfers, checking the slot's state before each one; the kernel's
  /// copies (pipe, socket, page cache) are allowed (a non-promise).
  action writeChunk(p: int, t: int): bool = {
    val k = writingOf(s.pc.get(p).get(t))
    val m = s.mem.get(p).get(k.slot)
    all {
      s.alive.get(p).contains(t),
      not(s.ended.get(p)),
      isWriting(s.pc.get(p).get(t)),
      h(s, p, k.slot).state != Dead,
      m > 0,
      not(s.sent.contains(m)),
      s' = { ...s, sent: s.sent.union(Set(m)) },
    }
  }

  /// Design: The core > Exports and files. The writer stops and releases.
  action writeEnd(p: int, t: int): bool = all {
    isWriting(s.pc.get(p).get(t)),
    enter(p, t, OWriteEnd(writingOf(s.pc.get(p).get(t)))),
  }

  // ------------------------------------------------------------ fork, exit

  /// Design: The core > Fork. A thread of the parent forks. pthread_atfork
  /// handlers take the lock before the fork and re-initialise it in the
  /// child (NoAtfork: the child inherits the lock as it is). The child has
  /// the forking thread only, the headers, and per backing no mapping
  /// (memfd_secret, MADV_DONTFORK) or zeros (fallback, MADV_WIPEONFORK).
  action fork(t: int): bool = all {
    FORKS,
    s.alive.get(0).contains(t),
    not(s.ended.get(0)),
    s.pc.get(0).get(t) == Idle,
    s.alive.get(1) == Set(),
    not(s.ended.get(1)),
    MUTATION == NoAtfork or MUTATION == UnlockedHeaders or s.lock.get(0) == -1,
    s' = { ...s,
      hdr: s.hdr.set(1, s.hdr.get(0)),
      mem: s.mem.set(1, SLOT_IDS.mapBy(sl => if (BACKING == Secretmem) -1 else 0)),
      pc: s.pc.set(1, THREAD_IDS.mapBy(u => if (u == t) Idle else Done)),
      holds: s.holds.set(1, THREAD_IDS.mapBy(u => if (u == t) s.holds.get(0).get(t) else Set())),
      lock: s.lock.set(1, if (MUTATION == NoAtfork) s.lock.get(0) else -1),
      epochs: s.epochs.set(1, s.epochs.get(0)),
      tokens: s.tokens.set(1, s.tokens.get(0)),
      alive: s.alive.set(1, Set(t)),
      armed: s.armed.set(1, false),
      verdict: s.verdict.set(1, s.verdict.get(0)),
    },
  }

  /// Design: The core > Fork. The child re-arms: every inherited epoch is
  /// retired, the dead chunks dropped; it may then hold secrets of its own.
  action rearm(t: int): bool = all {
    s.alive.get(1).contains(t),
    not(s.ended.get(1)),
    not(s.armed.get(1)),
    s.pc.get(1).get(t) == Idle,
    MUTATION == NoAtfork or MUTATION == UnlockedHeaders or s.lock.get(1) == -1,
    s' = { ...s,
      hdr: s.hdr.set(1, SLOT_IDS.mapBy(sl => { ...h(s, 1, sl), state: Free, holders: 0, writer: -1 })),
      mem: s.mem.set(1, SLOT_IDS.mapBy(sl => 0)),
      holds: s.holds.set(1, THREAD_IDS.mapBy(u => Set())),
      armed: s.armed.set(1, true),
    },
  }

  /// Design: The core > Erasure. A thread calls exit from Idle, or a signal
  /// handler calls it on a thread interrupted inside the core.
  action exitStart(p: int, t: int): bool = all {
    EXITS,
    s.alive.get(p).contains(t),
    not(s.ended.get(p)),
    THREAD_IDS.forall(u => match s.pc.get(p).get(u) { | Exiting(_) => false | _ => true }),
    match s.pc.get(p).get(t) {
      | Idle => true
      | InCore(_) => true
      | _ => false
    },
    s' = go(s, p, t, Exiting(0), Ok),
  }

  /// Design: The core > Erasure. The exit handler: sets the closing flag,
  /// lets holders run (a bounded wait: the other threads' steps), takes the
  /// lock with a bounded trylock (BlockingExitLock: waits on it), wipes every
  /// unheld slot, reports the held ones, and the process ends.
  action exitStep(p: int, t: int): bool = {
    val k = exitingOf(s.pc.get(p).get(t))
    val owner = s.lock.get(p)
    val unheld = SLOT_IDS.filter(sl => h(s, p, sl).holders == 0 and h(s, p, sl).writer == -1)
    val held = SLOT_IDS.exclude(unheld)
    val wipedSecrets = unheld.map(sl => s.mem.get(p).get(sl)).filter(x => x > 0)
    val heldSecrets = held.map(sl => s.mem.get(p).get(sl)).filter(x => x > 0)
    all {
      s.alive.get(p).contains(t),
      not(s.ended.get(p)),
      isExiting(s.pc.get(p).get(t)),
      if (k == 0)
        s' = go({ ...s, closing: s.closing.set(p, true) }, p, t, Exiting(1), Ok)
      else if (k == 1)
        if (owner == -1 or MUTATION == UnlockedHeaders)
          s' = go({ ...s, lock: s.lock.set(p, t) }, p, t, Exiting(2), Ok)
        else if (MUTATION == BlockingExitLock)
          // waits on the lock; on its own, it waits forever
          all { owner == t, s' = flag(s, true, "selfDeadlock") }
        else if (s.trylocks.get(p) + 1 >= MAX_TRYLOCK)
          // gives up: reports, and the process ends without the wipe
          s' = endProcess({ ...s, exitFailed: true }, p)
        else
          s' = { ...s, trylocks: s.trylocks.set(p, s.trylocks.get(p) + 1) }
      else
        s' = endProcess({ ...s,
          mem: s.mem.set(p, SLOT_IDS.mapBy(sl => if (unheld.contains(sl)) 0 else s.mem.get(p).get(sl))),
          erased: s.erased.union(wipedSecrets),
          reported: s.reported.union(heldSecrets),
          lock: s.lock.set(p, -1),
        }, p),
    }
  }

  // ------------------------------------------------------------------ step

  /// Model only: every step of every thread of every process.
  action step = {
    nondet p = ACTIVE.oneOf()
    nondet t = THREAD_IDS.oneOf()
    any {
      startOp(p, t),
      commit(p, t),
      wipe(p, t),
      freeAfterWipe(p, t),
      fillWrite(p, t),
      fillEnd(p, t),
      consumerStart(p, t),
      consumerFinish(p, t),
      releaseFresh(p, t),
      writeChunk(p, t),
      writeEnd(p, t),
      fork(t),
      rearm(t),
      exitStart(p, t),
      exitStep(p, t),
    }
  }

  // ------------------------------------------------------------ invariants

  /// Design: The core > Erasure. 1. The core never wipes under a holder.
  val noWipeUnderHolder = not(s.bad.contains("wipedUnderHolder"))

  /// Design: The core > Slots and tokens. 2. No two live slots of a process
  /// share an epoch, and every epoch is below the counter.
  val epochsUnique = PROCS.forall(p => s.armed.get(p) implies
    SLOT_IDS.forall(a => SLOT_IDS.forall(b =>
      (a != b and h(s, p, a).state != Free and h(s, p, b).state != Free)
        implies h(s, p, a).epoch != h(s, p, b).epoch)))

  /// Design: The core > Slots and tokens. 3. A token only ever reaches the
  /// occupant it was issued for.
  val tokenReachesOwn = not(s.bad.contains("crossedToken"))

  /// Design: The core > Filling a slot. 4. An empty slot is never used.
  val noEmptyUse = not(s.bad.contains("emptyUsed"))

  /// Design: The core > Filling a slot. 5. A filled slot never holds zeros
  /// (in a process whose slots are its own: armed, not ended).
  val filledNotZero = PROCS.forall(p => (s.armed.get(p) and not(s.ended.get(p))) implies
    SLOT_IDS.forall(sl => h(s, p, sl).state == Filled implies s.mem.get(p).get(sl) > 0))

  /// Design: The core > Filling a slot. 6. A slot is filled once.
  val fillOnce = not(s.bad.contains("filledTwice"))

  /// Design: The core > Exports and files. 7. No export after destroy.
  val noExportAfterDestroy = not(s.bad.contains("exportDead"))

  /// Design: What Oubliette promises > Confinement. 8. No secret is left in
  /// a place the design forbids (here, the host heap).
  val confinement = s.heap == Set()

  /// Design: What Oubliette promises > Erasure. 9. An erased secret is in no
  /// slot and no frame of a live process.
  val erasure = PROCS.forall(p => not(s.ended.get(p)) implies
    s.erased.intersect(memSecrets(s, p).union(frameSecrets(s, p))) == Set())

  /// Design: The core > Fork. 10. A child computes on no inherited slot.
  val childNoInheritedUse = not(s.bad.contains("childInherited"))

  /// Design: The core > Fork; Erasure. 11. The lock is free or held by a live
  /// thread of the process, and no thread waits on a lock it holds.
  val lockOwnerLive = and {
    not(s.bad.contains("selfDeadlock")),
    PROCS.forall(p => not(s.ended.get(p)) and s.alive.get(p) != Set() implies
      (s.lock.get(p) == -1 or s.alive.get(p).contains(s.lock.get(p)))),
  }

  /// Design: The core > Slots and tokens. 12. Use counts never underflow and
  /// match the holders (in a process whose slots are its own).
  val noReleaseUnderflow = and {
    not(s.bad.contains("underflow")),
    PROCS.forall(p => (s.armed.get(p) and not(s.ended.get(p))) implies
      SLOT_IDS.forall(sl => h(s, p, sl).holders ==
        THREAD_IDS.fold(0, (n, t) => if (s.holds.get(p).get(t).contains(sl)) n + 1 else n))),
  }

  /// Design: The core > Erasure. 13. What a process leaves behind at its end
  /// was held and reported, unless the exit handler gave up and reported that.
  val exitWipesUnheld = s.exitFailed or s.residue.subseteq(s.reported)

  /// Design: The core > Slots and tokens. 14. Headers change under the lock only.
  val headerUnderLock = not(s.bad.contains("unlockedUpdate"))

  /// Model only: every invariant but headerUnderLock, to see what an update
  /// outside the lock breaks downstream (UnlockedHeaders).
  val safetyButLock = and {
    noWipeUnderHolder, epochsUnique, tokenReachesOwn, noEmptyUse, filledNotZero,
    fillOnce, noExportAfterDestroy, confinement, erasure, childNoInheritedUse,
    lockOwnerLive, noReleaseUnderflow, exitWipesUnheld,
  }

  /// Model only: every invariant of the design.
  val safety = and {
    noWipeUnderHolder, epochsUnique, tokenReachesOwn, noEmptyUse, filledNotZero,
    fillOnce, noExportAfterDestroy, confinement, erasure, childNoInheritedUse,
    lockOwnerLive, noReleaseUnderflow, exitWipesUnheld, headerUnderLock,
  }

  // ------------------------------------------------------------- witnesses

  /// Model only: a slot of the parent is filled.
  val wFilled = SLOT_IDS.exists(sl => h(s, 0, sl).state == Filled)
  /// Model only: a slot of the parent is held.
  val wHeld = SLOT_IDS.exists(sl => h(s, 0, sl).holders > 0)
  /// Model only: a slot of the parent is dead with holders.
  val wDeadHeld = SLOT_IDS.exists(sl => h(s, 0, sl).state == Dead and h(s, 0, sl).holders > 0)
  /// Model only: a secret has been erased.
  val wErased = s.erased != Set()
  /// Model only: a slot was freed after a wipe and created again.
  val wRecreated = s.nextCreation >= 2
  /// Model only: a child exists.
  val wChild = s.alive.get(1) != Set()
  /// Model only: a consumer is computing.
  val wComputing = PROCS.exists(p => THREAD_IDS.exists(t => isCompute(s.pc.get(p).get(t))))
  /// Model only: a process ended.
  val wEnded = s.ended.get(0)
}
