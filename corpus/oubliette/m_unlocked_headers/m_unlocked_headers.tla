-------------------------- MODULE m_unlocked_headers --------------------------

EXTENDS Integers, Sequences, FiniteSets, TLC, Apalache, Variants

(*
  @type: (() => Fallback({ tag: Str }) | Secretmem({ tag: Str }));
*)
Fallback == Variant("Fallback", [tag |-> "UNIT"])

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
UnlockedHeaders == Variant("UnlockedHeaders", [tag |-> "UNIT"])

VARIABLE
  (*
    @type: { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) };
  *)
  m_unlocked_headers_oubliette_s

(*
  @type: (() => Set(Int));
*)
m_unlocked_headers_oubliette_PROCS == { 0, 1 }

(*
  @type: (() => Int);
*)
m_unlocked_headers_oubliette_NUM_SLOTS == 2

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
m_unlocked_headers_oubliette_Free == Variant("Free", [tag |-> "UNIT"])

(*
  @type: (() => Int);
*)
m_unlocked_headers_oubliette_NUM_THREADS == 2

(*
  @type: (() => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
m_unlocked_headers_oubliette_Idle == Variant("Idle", [tag |-> "UNIT"])

(*
  @type: (() => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
m_unlocked_headers_oubliette_Done == Variant("Done", [tag |-> "UNIT"])

(*
  @type: (() => { creation: Int, epoch: Int, slot: Int });
*)
m_unlocked_headers_oubliette_NO_TOKEN ==
  [slot |-> 0, epoch |-> 0, creation |-> -1]

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_FORKS == FALSE

(*
  @type: (() => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_OCreate == Variant("OCreate", [tag |-> "UNIT"])

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_OAcquire(m_unlocked_headers_oubliette___OAcquireParam_527) ==
  Variant("OAcquire", m_unlocked_headers_oubliette___OAcquireParam_527)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_OAcquireFresh(m_unlocked_headers_oubliette___OAcquireFreshParam_533) ==
  Variant("OAcquireFresh", m_unlocked_headers_oubliette___OAcquireFreshParam_533)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_ORelease(m_unlocked_headers_oubliette___OReleaseParam_539) ==
  Variant("ORelease", m_unlocked_headers_oubliette___OReleaseParam_539)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_ODestroy(m_unlocked_headers_oubliette___ODestroyParam_551) ==
  Variant("ODestroy", m_unlocked_headers_oubliette___ODestroyParam_551)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_OFillStart(m_unlocked_headers_oubliette___OFillStartParam_557) ==
  Variant("OFillStart", m_unlocked_headers_oubliette___OFillStartParam_557)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_OExport(m_unlocked_headers_oubliette___OExportParam_569) ==
  Variant("OExport", m_unlocked_headers_oubliette___OExportParam_569)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_OWriteStart(m_unlocked_headers_oubliette___OWriteStartParam_575) ==
  Variant("OWriteStart", m_unlocked_headers_oubliette___OWriteStartParam_575)

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
m_unlocked_headers_oubliette_NoChildCheck ==
  Variant("NoChildCheck", [tag |-> "UNIT"])

(*
  @type: (((Int -> (Int -> a)), Int, Int, a) => (Int -> (Int -> a)));
*)
m_unlocked_headers_oubliette_upd(m_unlocked_headers_oubliette_m_891, m_unlocked_headers_oubliette_p_891,
m_unlocked_headers_oubliette_k_891, m_unlocked_headers_oubliette_v_891) ==
  [
    m_unlocked_headers_oubliette_m_891 EXCEPT
      ![m_unlocked_headers_oubliette_p_891] =
        [
          m_unlocked_headers_oubliette_m_891[m_unlocked_headers_oubliette_p_891]
            EXCEPT
            ![m_unlocked_headers_oubliette_k_891] =
              m_unlocked_headers_oubliette_v_891
        ]
  ]

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
m_unlocked_headers_oubliette_Ok == Variant("Ok", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
m_unlocked_headers_oubliette_Child == Variant("Child", [tag |-> "UNIT"])

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_EXITS == FALSE

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
m_unlocked_headers_oubliette_UnlockedHeaders ==
  Variant("UnlockedHeaders", [tag |-> "UNIT"])

(*
  @type: (() => Int);
*)
m_unlocked_headers_oubliette_MAX_CREATIONS == 3

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int) => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
*)
m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_st_907, m_unlocked_headers_oubliette_p_907,
m_unlocked_headers_oubliette_sl_907) ==
  m_unlocked_headers_oubliette_st_907["hdr"][m_unlocked_headers_oubliette_p_907][
    m_unlocked_headers_oubliette_sl_907
  ]

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
m_unlocked_headers_oubliette_EpochReuse ==
  Variant("EpochReuse", [tag |-> "UNIT"])

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
m_unlocked_headers_oubliette_Empty == Variant("Empty", [tag |-> "UNIT"])

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Bool, Str) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_flag(m_unlocked_headers_oubliette_st_938, m_unlocked_headers_oubliette_cond_938,
m_unlocked_headers_oubliette_name_938) ==
  IF m_unlocked_headers_oubliette_cond_938
  THEN [
    m_unlocked_headers_oubliette_st_938 EXCEPT
      !["bad"] =
        m_unlocked_headers_oubliette_st_938["bad"]
          \union {m_unlocked_headers_oubliette_name_938}
  ]
  ELSE m_unlocked_headers_oubliette_st_938

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
m_unlocked_headers_oubliette_Wiping == Variant("Wiping", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
m_unlocked_headers_oubliette_Stale == Variant("Stale", [tag |-> "UNIT"])

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
m_unlocked_headers_oubliette_Dead == Variant("Dead", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
m_unlocked_headers_oubliette_Destroyed == Variant("Destroyed", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
m_unlocked_headers_oubliette_Closing == Variant("Closing", [tag |-> "UNIT"])

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
m_unlocked_headers_oubliette_Filled == Variant("Filled", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
m_unlocked_headers_oubliette_IsEmpty == Variant("IsEmpty", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
m_unlocked_headers_oubliette_Busy == Variant("Busy", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
m_unlocked_headers_oubliette_AlreadyFilled ==
  Variant("AlreadyFilled", [tag |-> "UNIT"])

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
m_unlocked_headers_oubliette_Filling == Variant("Filling", [tag |-> "UNIT"])

(*
  @type: (({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
m_unlocked_headers_oubliette_Fill(m_unlocked_headers_oubliette___FillParam_629) ==
  Variant("Fill", m_unlocked_headers_oubliette___FillParam_629)

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
m_unlocked_headers_oubliette_DoubleRelease ==
  Variant("DoubleRelease", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
m_unlocked_headers_oubliette_NoHolder == Variant("NoHolder", [tag |-> "UNIT"])

(*
  @type: (({ creation: Int, slot: Int }) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
m_unlocked_headers_oubliette_Wipe(m_unlocked_headers_oubliette___WipeParam_623) ==
  Variant("Wipe", m_unlocked_headers_oubliette___WipeParam_623)

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
m_unlocked_headers_oubliette_PlainFreshRelease ==
  Variant("PlainFreshRelease", [tag |-> "UNIT"])

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
m_unlocked_headers_oubliette_WipeOnDestroy ==
  Variant("WipeOnDestroy", [tag |-> "UNIT"])

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
m_unlocked_headers_oubliette_ExportAfterDestroy ==
  Variant("ExportAfterDestroy", [tag |-> "UNIT"])

(*
  @type: (({ tok: { creation: Int, epoch: Int, slot: Int } }) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
m_unlocked_headers_oubliette_Writing(m_unlocked_headers_oubliette___WritingParam_641) ==
  Variant("Writing", m_unlocked_headers_oubliette___WritingParam_641)

(*
  @type: ((OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int })) => Int);
*)
m_unlocked_headers_oubliette_opSlot(m_unlocked_headers_oubliette_op_1534) ==
  CASE VariantTag(m_unlocked_headers_oubliette_op_1534) = "OCreate"
      -> LET (*
        @type: (({ tag: Str }) => Int);
      *)
      __QUINT_LAMBDA12(m_unlocked_headers_oubliette___1499) == 0
      IN
      __QUINT_LAMBDA12((VariantGetUnsafe("OCreate", m_unlocked_headers_oubliette_op_1534)))
    [] VariantTag(m_unlocked_headers_oubliette_op_1534) = "OAcquire"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA13(m_unlocked_headers_oubliette_k_1502) ==
        m_unlocked_headers_oubliette_k_1502["slot"]
      IN
      __QUINT_LAMBDA13((VariantGetUnsafe("OAcquire", m_unlocked_headers_oubliette_op_1534)))
    [] VariantTag(m_unlocked_headers_oubliette_op_1534) = "OAcquireFresh"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA14(m_unlocked_headers_oubliette_k_1505) ==
        m_unlocked_headers_oubliette_k_1505["slot"]
      IN
      __QUINT_LAMBDA14((VariantGetUnsafe("OAcquireFresh", m_unlocked_headers_oubliette_op_1534)))
    [] VariantTag(m_unlocked_headers_oubliette_op_1534) = "ORelease"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA15(m_unlocked_headers_oubliette_k_1508) ==
        m_unlocked_headers_oubliette_k_1508["slot"]
      IN
      __QUINT_LAMBDA15((VariantGetUnsafe("ORelease", m_unlocked_headers_oubliette_op_1534)))
    [] VariantTag(m_unlocked_headers_oubliette_op_1534) = "OReleaseFresh"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA16(m_unlocked_headers_oubliette_k_1511) ==
        m_unlocked_headers_oubliette_k_1511["slot"]
      IN
      __QUINT_LAMBDA16((VariantGetUnsafe("OReleaseFresh", m_unlocked_headers_oubliette_op_1534)))
    [] VariantTag(m_unlocked_headers_oubliette_op_1534) = "ODestroy"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA17(m_unlocked_headers_oubliette_k_1514) ==
        m_unlocked_headers_oubliette_k_1514["slot"]
      IN
      __QUINT_LAMBDA17((VariantGetUnsafe("ODestroy", m_unlocked_headers_oubliette_op_1534)))
    [] VariantTag(m_unlocked_headers_oubliette_op_1534) = "OFillStart"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA18(m_unlocked_headers_oubliette_k_1517) ==
        m_unlocked_headers_oubliette_k_1517["slot"]
      IN
      __QUINT_LAMBDA18((VariantGetUnsafe("OFillStart", m_unlocked_headers_oubliette_op_1534)))
    [] VariantTag(m_unlocked_headers_oubliette_op_1534) = "OFillEnd"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA19(m_unlocked_headers_oubliette_k_1520) ==
        m_unlocked_headers_oubliette_k_1520["slot"]
      IN
      __QUINT_LAMBDA19((VariantGetUnsafe("OFillEnd", m_unlocked_headers_oubliette_op_1534)))
    [] VariantTag(m_unlocked_headers_oubliette_op_1534) = "OExport"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA20(m_unlocked_headers_oubliette_k_1523) ==
        m_unlocked_headers_oubliette_k_1523["slot"]
      IN
      __QUINT_LAMBDA20((VariantGetUnsafe("OExport", m_unlocked_headers_oubliette_op_1534)))
    [] VariantTag(m_unlocked_headers_oubliette_op_1534) = "OWriteStart"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA21(m_unlocked_headers_oubliette_k_1526) ==
        m_unlocked_headers_oubliette_k_1526["slot"]
      IN
      __QUINT_LAMBDA21((VariantGetUnsafe("OWriteStart", m_unlocked_headers_oubliette_op_1534)))
    [] VariantTag(m_unlocked_headers_oubliette_op_1534) = "OWriteEnd"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA22(m_unlocked_headers_oubliette_k_1529) ==
        m_unlocked_headers_oubliette_k_1529["slot"]
      IN
      __QUINT_LAMBDA22((VariantGetUnsafe("OWriteEnd", m_unlocked_headers_oubliette_op_1534)))
    [] VariantTag(m_unlocked_headers_oubliette_op_1534) = "OFree"
      -> LET (*
        @type: ((Int) => Int);
      *)
      __QUINT_LAMBDA23(m_unlocked_headers_oubliette_sl_1532) ==
        m_unlocked_headers_oubliette_sl_1532
      IN
      __QUINT_LAMBDA23((VariantGetUnsafe("OFree", m_unlocked_headers_oubliette_op_1534)))

(*
  @type: (({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
m_unlocked_headers_oubliette_InCore(m_unlocked_headers_oubliette___InCoreParam_617) ==
  Variant("InCore", m_unlocked_headers_oubliette___InCoreParam_617)

(*
  @type: ((Int) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_OFree(m_unlocked_headers_oubliette___OFreeParam_587) ==
  Variant("OFree", m_unlocked_headers_oubliette___OFreeParam_587)

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
m_unlocked_headers_oubliette_isInCore(m_unlocked_headers_oubliette_x_2766) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2766) = "InCore"
      -> LET (*
        @type: (({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) => Bool);
      *)
      __QUINT_LAMBDA26(m_unlocked_headers_oubliette___2761) == TRUE
      IN
      __QUINT_LAMBDA26((VariantGetUnsafe("InCore", m_unlocked_headers_oubliette_x_2766)))
    [] OTHER
      -> (LET (*
        @type: ((d) => Bool);
      *)
      __QUINT_LAMBDA27(m_unlocked_headers_oubliette___2764) == FALSE
      IN
      __QUINT_LAMBDA27({}))

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { creation: Int, slot: Int });
*)
m_unlocked_headers_oubliette_wipeOf(m_unlocked_headers_oubliette_x_2825) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2825) = "Wipe"
      -> LET (*
        @type: (({ creation: Int, slot: Int }) => { creation: Int, slot: Int });
      *)
      __QUINT_LAMBDA28(m_unlocked_headers_oubliette_w_2820) ==
        m_unlocked_headers_oubliette_w_2820
      IN
      __QUINT_LAMBDA28((VariantGetUnsafe("Wipe", m_unlocked_headers_oubliette_x_2825)))
    [] OTHER
      -> (LET (*
        @type: ((e) => { creation: Int, slot: Int });
      *)
      __QUINT_LAMBDA29(m_unlocked_headers_oubliette___2823) ==
        [slot |-> 0, creation |-> -3]
      IN
      __QUINT_LAMBDA29({}))

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
m_unlocked_headers_oubliette_isWipe(m_unlocked_headers_oubliette_x_2803) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2803) = "Wipe"
      -> LET (*
        @type: (({ creation: Int, slot: Int }) => Bool);
      *)
      __QUINT_LAMBDA30(m_unlocked_headers_oubliette___2798) == TRUE
      IN
      __QUINT_LAMBDA30((VariantGetUnsafe("Wipe", m_unlocked_headers_oubliette_x_2803)))
    [] OTHER
      -> (LET (*
        @type: ((f) => Bool);
      *)
      __QUINT_LAMBDA31(m_unlocked_headers_oubliette___2801) == FALSE
      IN
      __QUINT_LAMBDA31({}))

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
m_unlocked_headers_oubliette_BytesGenerator ==
  Variant("BytesGenerator", [tag |-> "UNIT"])

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
m_unlocked_headers_oubliette_isFill(m_unlocked_headers_oubliette_x_2840) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2840) = "Fill"
      -> LET (*
        @type: (({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) => Bool);
      *)
      __QUINT_LAMBDA34(m_unlocked_headers_oubliette___2835) == TRUE
      IN
      __QUINT_LAMBDA34((VariantGetUnsafe("Fill", m_unlocked_headers_oubliette_x_2840)))
    [] OTHER
      -> (LET (*
        @type: ((h) => Bool);
      *)
      __QUINT_LAMBDA35(m_unlocked_headers_oubliette___2838) == FALSE
      IN
      __QUINT_LAMBDA35({}))

(*
  @type: (() => Int);
*)
m_unlocked_headers_oubliette_MAX_SECRETS == 3

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_OFillEnd(m_unlocked_headers_oubliette___OFillEndParam_563) ==
  Variant("OFillEnd", m_unlocked_headers_oubliette___OFillEndParam_563)

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_USE_CHECK == TRUE

(*
  @type: (({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
m_unlocked_headers_oubliette_Compute(m_unlocked_headers_oubliette___ComputeParam_635) ==
  Variant("Compute", m_unlocked_headers_oubliette___ComputeParam_635)

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
m_unlocked_headers_oubliette_isCompute(m_unlocked_headers_oubliette_x_2876) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2876) = "Compute"
      -> LET (*
        @type: (({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) => Bool);
      *)
      __QUINT_LAMBDA38(m_unlocked_headers_oubliette___2871) == TRUE
      IN
      __QUINT_LAMBDA38((VariantGetUnsafe("Compute", m_unlocked_headers_oubliette_x_2876)))
    [] OTHER
      -> (LET (*
        @type: ((j) => Bool);
      *)
      __QUINT_LAMBDA39(m_unlocked_headers_oubliette___2874) == FALSE
      IN
      __QUINT_LAMBDA39({}))

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_OReleaseFresh(m_unlocked_headers_oubliette___OReleaseFreshParam_545) ==
  Variant("OReleaseFresh", m_unlocked_headers_oubliette___OReleaseFreshParam_545)

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
m_unlocked_headers_oubliette_isWriting(m_unlocked_headers_oubliette_x_2915) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2915) = "Writing"
      -> LET (*
        @type: (({ tok: { creation: Int, epoch: Int, slot: Int } }) => Bool);
      *)
      __QUINT_LAMBDA42(m_unlocked_headers_oubliette___2910) == TRUE
      IN
      __QUINT_LAMBDA42((VariantGetUnsafe("Writing", m_unlocked_headers_oubliette_x_2915)))
    [] OTHER
      -> (LET (*
        @type: ((l) => Bool);
      *)
      __QUINT_LAMBDA43(m_unlocked_headers_oubliette___2913) == FALSE
      IN
      __QUINT_LAMBDA43({}))

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
m_unlocked_headers_oubliette_OWriteEnd(m_unlocked_headers_oubliette___OWriteEndParam_581) ==
  Variant("OWriteEnd", m_unlocked_headers_oubliette___OWriteEndParam_581)

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
m_unlocked_headers_oubliette_NoAtfork == Variant("NoAtfork", [tag |-> "UNIT"])

(*
  @type: (() => Fallback({ tag: Str }) | Secretmem({ tag: Str }));
*)
m_unlocked_headers_oubliette_Secretmem == Variant("Secretmem", [tag |-> "UNIT"])

(*
  @type: ((Int) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
m_unlocked_headers_oubliette_Exiting(m_unlocked_headers_oubliette___ExitingParam_647) ==
  Variant("Exiting", m_unlocked_headers_oubliette___ExitingParam_647)

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Int);
*)
m_unlocked_headers_oubliette_exitingOf(m_unlocked_headers_oubliette_x_2963) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2963) = "Exiting"
      -> LET (*
        @type: ((Int) => Int);
      *)
      __QUINT_LAMBDA49(m_unlocked_headers_oubliette_k_2958) ==
        m_unlocked_headers_oubliette_k_2958
      IN
      __QUINT_LAMBDA49((VariantGetUnsafe("Exiting", m_unlocked_headers_oubliette_x_2963)))
    [] OTHER
      -> (LET (*
        @type: ((o) => Int);
      *)
      __QUINT_LAMBDA50(m_unlocked_headers_oubliette___2961) == -1
      IN
      __QUINT_LAMBDA50({}))

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
m_unlocked_headers_oubliette_isExiting(m_unlocked_headers_oubliette_x_2947) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2947) = "Exiting"
      -> LET (*
        @type: ((Int) => Bool);
      *)
      __QUINT_LAMBDA51(m_unlocked_headers_oubliette___2942) == TRUE
      IN
      __QUINT_LAMBDA51((VariantGetUnsafe("Exiting", m_unlocked_headers_oubliette_x_2947)))
    [] OTHER
      -> (LET (*
        @type: ((p) => Bool);
      *)
      __QUINT_LAMBDA52(m_unlocked_headers_oubliette___2945) == FALSE
      IN
      __QUINT_LAMBDA52({}))

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
m_unlocked_headers_oubliette_BlockingExitLock ==
  Variant("BlockingExitLock", [tag |-> "UNIT"])

(*
  @type: (() => Int);
*)
m_unlocked_headers_oubliette_MAX_TRYLOCK == 2

(*
  @type: (() => Set(Int));
*)
m_unlocked_headers_oubliette_SLOT_IDS ==
  0 .. m_unlocked_headers_oubliette_NUM_SLOTS - 1

(*
  @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
*)
m_unlocked_headers_oubliette_FREE_HEADER ==
  [state |-> m_unlocked_headers_oubliette_Free,
    holders |-> 0,
    writer |-> -1,
    epoch |-> 0,
    creation |-> -1]

(*
  @type: (() => Set(Int));
*)
m_unlocked_headers_oubliette_THREAD_IDS ==
  0 .. m_unlocked_headers_oubliette_NUM_THREADS - 1

(*
  @type: (() => Set(Int));
*)
m_unlocked_headers_oubliette_ACTIVE ==
  IF m_unlocked_headers_oubliette_FORKS THEN { 0, 1 } ELSE {0}

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
m_unlocked_headers_oubliette_MUTATION == UnlockedHeaders

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }), AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str })) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_1027, m_unlocked_headers_oubliette_p_1027,
m_unlocked_headers_oubliette_t_1027, m_unlocked_headers_oubliette_nextPc_1027, m_unlocked_headers_oubliette_out_1027) ==
  [
    [
      m_unlocked_headers_oubliette_st_1027 EXCEPT
        !["pc"] =
          m_unlocked_headers_oubliette_upd(m_unlocked_headers_oubliette_st_1027[
            "pc"
          ], m_unlocked_headers_oubliette_p_1027, m_unlocked_headers_oubliette_t_1027,
          m_unlocked_headers_oubliette_nextPc_1027)
    ] EXCEPT
      !["lastOk"] =
        m_unlocked_headers_oubliette_out_1027 = m_unlocked_headers_oubliette_Ok
  ]

(*
  @type: (({ creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, { creation: Int, epoch: Int, slot: Int }) => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
m_unlocked_headers_oubliette_tokState(m_unlocked_headers_oubliette_hd_974, m_unlocked_headers_oubliette_tok_974) ==
  IF (m_unlocked_headers_oubliette_hd_974["epoch"]
        /= m_unlocked_headers_oubliette_tok_974["epoch"]
      \/ m_unlocked_headers_oubliette_hd_974["state"]
        = m_unlocked_headers_oubliette_Free)
    \/ m_unlocked_headers_oubliette_hd_974["state"]
      = m_unlocked_headers_oubliette_Wiping
  THEN m_unlocked_headers_oubliette_Stale
  ELSE IF m_unlocked_headers_oubliette_hd_974["state"]
    = m_unlocked_headers_oubliette_Dead
  THEN m_unlocked_headers_oubliette_Destroyed
  ELSE m_unlocked_headers_oubliette_Ok

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, { creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_crossed(m_unlocked_headers_oubliette_st_999, m_unlocked_headers_oubliette_hd_999,
m_unlocked_headers_oubliette_tok_999) ==
  m_unlocked_headers_oubliette_flag(m_unlocked_headers_oubliette_st_999, (m_unlocked_headers_oubliette_tok_999[
      "creation"
    ]
      >= 0
    /\ m_unlocked_headers_oubliette_tok_999["creation"]
      /= m_unlocked_headers_oubliette_hd_999["creation"]), "crossedToken")

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { tok: { creation: Int, epoch: Int, slot: Int }, written: Bool });
*)
m_unlocked_headers_oubliette_fillOf(m_unlocked_headers_oubliette_x_2861) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2861) = "Fill"
      -> LET (*
        @type: (({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) => { tok: { creation: Int, epoch: Int, slot: Int }, written: Bool });
      *)
      __QUINT_LAMBDA32(m_unlocked_headers_oubliette_f_2856) ==
        m_unlocked_headers_oubliette_f_2856
      IN
      __QUINT_LAMBDA32((VariantGetUnsafe("Fill", m_unlocked_headers_oubliette_x_2861)))
    [] OTHER
      -> (LET (*
        @type: ((g) => { tok: { creation: Int, epoch: Int, slot: Int }, written: Bool });
      *)
      __QUINT_LAMBDA33(m_unlocked_headers_oubliette___2859) ==
        [tok |-> m_unlocked_headers_oubliette_NO_TOKEN, written |-> FALSE]
      IN
      __QUINT_LAMBDA33({}))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }) => Bool);
*)
m_unlocked_headers_oubliette_canDraw(m_unlocked_headers_oubliette_st_917) ==
  m_unlocked_headers_oubliette_st_917["nextSecret"]
    <= m_unlocked_headers_oubliette_MAX_SECRETS

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } });
*)
m_unlocked_headers_oubliette_computeOf(m_unlocked_headers_oubliette_x_2900) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2900) = "Compute"
      -> LET (*
        @type: (({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) => { frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } });
      *)
      __QUINT_LAMBDA36(m_unlocked_headers_oubliette_c_2895) ==
        m_unlocked_headers_oubliette_c_2895
      IN
      __QUINT_LAMBDA36((VariantGetUnsafe("Compute", m_unlocked_headers_oubliette_x_2900)))
    [] OTHER
      -> (LET (*
        @type: ((i) => { frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } });
      *)
      __QUINT_LAMBDA37(m_unlocked_headers_oubliette___2898) ==
        [input |-> m_unlocked_headers_oubliette_NO_TOKEN,
          output |-> m_unlocked_headers_oubliette_NO_TOKEN,
          frame |-> 0]
      IN
      __QUINT_LAMBDA37({}))

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { creation: Int, epoch: Int, slot: Int });
*)
m_unlocked_headers_oubliette_writingOf(m_unlocked_headers_oubliette_x_2932) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2932) = "Writing"
      -> LET (*
        @type: (({ tok: { creation: Int, epoch: Int, slot: Int } }) => { creation: Int, epoch: Int, slot: Int });
      *)
      __QUINT_LAMBDA40(m_unlocked_headers_oubliette_w_2927) ==
        m_unlocked_headers_oubliette_w_2927["tok"]
      IN
      __QUINT_LAMBDA40((VariantGetUnsafe("Writing", m_unlocked_headers_oubliette_x_2932)))
    [] OTHER
      -> (LET (*
        @type: ((k) => { creation: Int, epoch: Int, slot: Int });
      *)
      __QUINT_LAMBDA41(m_unlocked_headers_oubliette___2930) ==
        m_unlocked_headers_oubliette_NO_TOKEN
      IN
      __QUINT_LAMBDA41({}))

(*
  @type: (() => Fallback({ tag: Str }) | Secretmem({ tag: Str }));
*)
m_unlocked_headers_oubliette_BACKING == Fallback

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_noWipeUnderHolder ==
  ~("wipedUnderHolder" \in m_unlocked_headers_oubliette_s["bad"])

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_tokenReachesOwn ==
  ~("crossedToken" \in m_unlocked_headers_oubliette_s["bad"])

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_noEmptyUse ==
  ~("emptyUsed" \in m_unlocked_headers_oubliette_s["bad"])

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_fillOnce ==
  ~("filledTwice" \in m_unlocked_headers_oubliette_s["bad"])

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_noExportAfterDestroy ==
  ~("exportDead" \in m_unlocked_headers_oubliette_s["bad"])

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_confinement ==
  m_unlocked_headers_oubliette_s["heap"] = {}

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_childNoInheritedUse ==
  ~("childInherited" \in m_unlocked_headers_oubliette_s["bad"])

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_lockOwnerLive ==
  ~("selfDeadlock" \in m_unlocked_headers_oubliette_s["bad"])
    /\ (\A m_unlocked_headers_oubliette_p_4905 \in m_unlocked_headers_oubliette_PROCS:
      ~(m_unlocked_headers_oubliette_s["ended"][
          m_unlocked_headers_oubliette_p_4905
        ])
        /\ m_unlocked_headers_oubliette_s["alive"][
          m_unlocked_headers_oubliette_p_4905
        ]
          /= {}
        => m_unlocked_headers_oubliette_s["lock"][
            m_unlocked_headers_oubliette_p_4905
          ]
            = -1
          \/ m_unlocked_headers_oubliette_s["lock"][
            m_unlocked_headers_oubliette_p_4905
          ]
            \in m_unlocked_headers_oubliette_s["alive"][
              m_unlocked_headers_oubliette_p_4905
            ])

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_exitWipesUnheld ==
  m_unlocked_headers_oubliette_s["exitFailed"]
    \/ m_unlocked_headers_oubliette_s["residue"]
      \subseteq m_unlocked_headers_oubliette_s["reported"]

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_init ==
  m_unlocked_headers_oubliette_s
    = [hdr |->
        [
          m_unlocked_headers_oubliette_p_1330 \in
            m_unlocked_headers_oubliette_PROCS |->
            [
              m_unlocked_headers_oubliette_sl_1328 \in
                m_unlocked_headers_oubliette_SLOT_IDS |->
                m_unlocked_headers_oubliette_FREE_HEADER
            ]
        ],
      mem |->
        [
          m_unlocked_headers_oubliette_p_1340 \in
            m_unlocked_headers_oubliette_PROCS |->
            [
              m_unlocked_headers_oubliette_sl_1338 \in
                m_unlocked_headers_oubliette_SLOT_IDS |->
                0
            ]
        ],
      pc |->
        [
          m_unlocked_headers_oubliette_p_1355 \in
            m_unlocked_headers_oubliette_PROCS |->
            [
              m_unlocked_headers_oubliette_t_1353 \in
                m_unlocked_headers_oubliette_THREAD_IDS |->
                IF m_unlocked_headers_oubliette_p_1355 = 0
                THEN m_unlocked_headers_oubliette_Idle
                ELSE m_unlocked_headers_oubliette_Done
            ]
        ],
      holds |->
        [
          m_unlocked_headers_oubliette_p_1365 \in
            m_unlocked_headers_oubliette_PROCS |->
            [
              m_unlocked_headers_oubliette_t_1363 \in
                m_unlocked_headers_oubliette_THREAD_IDS |->
                {}
            ]
        ],
      lock |->
        [
          m_unlocked_headers_oubliette_p_1372 \in
            m_unlocked_headers_oubliette_PROCS |->
            -1
        ],
      epochs |->
        [
          m_unlocked_headers_oubliette_p_1378 \in
            m_unlocked_headers_oubliette_PROCS |->
            1
        ],
      tokens |->
        [
          m_unlocked_headers_oubliette_p_1385 \in
            m_unlocked_headers_oubliette_PROCS |->
            {(m_unlocked_headers_oubliette_NO_TOKEN)}
        ],
      alive |->
        [
          m_unlocked_headers_oubliette_p_1396 \in
            m_unlocked_headers_oubliette_PROCS |->
            IF m_unlocked_headers_oubliette_p_1396 = 0
            THEN m_unlocked_headers_oubliette_THREAD_IDS
            ELSE {}
        ],
      armed |->
        [
          m_unlocked_headers_oubliette_p_1404 \in
            m_unlocked_headers_oubliette_PROCS |->
            m_unlocked_headers_oubliette_p_1404 = 0
        ],
      closing |->
        [
          m_unlocked_headers_oubliette_p_1410 \in
            m_unlocked_headers_oubliette_PROCS |->
            FALSE
        ],
      ended |->
        [
          m_unlocked_headers_oubliette_p_1416 \in
            m_unlocked_headers_oubliette_PROCS |->
            FALSE
        ],
      verdict |->
        [
          m_unlocked_headers_oubliette_p_1426 \in
            m_unlocked_headers_oubliette_PROCS |->
            [
              m_unlocked_headers_oubliette_sl_1424 \in
                m_unlocked_headers_oubliette_SLOT_IDS |->
                FALSE
            ]
        ],
      trylocks |->
        [
          m_unlocked_headers_oubliette_p_1432 \in
            m_unlocked_headers_oubliette_PROCS |->
            0
        ],
      lastOk |-> TRUE,
      nextSecret |-> 1,
      nextCreation |-> 0,
      exports |-> {},
      sent |-> {},
      heap |-> {},
      erased |-> {},
      residue |-> {},
      reported |-> {},
      exitFailed |-> FALSE,
      bad |-> {}]

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_ATOMIC ==
  (~m_unlocked_headers_oubliette_FORKS /\ ~m_unlocked_headers_oubliette_EXITS)
    /\ m_unlocked_headers_oubliette_MUTATION
      /= m_unlocked_headers_oubliette_UnlockedHeaders

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_unlock(m_unlocked_headers_oubliette_st_1077, m_unlocked_headers_oubliette_p_1077) ==
  IF m_unlocked_headers_oubliette_MUTATION
    = m_unlocked_headers_oubliette_UnlockedHeaders
  THEN m_unlocked_headers_oubliette_st_1077
  ELSE [
    m_unlocked_headers_oubliette_st_1077 EXCEPT
      !["lock"] =
        [
          m_unlocked_headers_oubliette_st_1077["lock"] EXCEPT
            ![m_unlocked_headers_oubliette_p_1077] = -1
        ]
  ]

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_writeHdr(m_unlocked_headers_oubliette_st_1055, m_unlocked_headers_oubliette_p_1055,
m_unlocked_headers_oubliette_sl_1055, m_unlocked_headers_oubliette_nh_1055, m_unlocked_headers_oubliette_t_1055) ==
  m_unlocked_headers_oubliette_flag([
    m_unlocked_headers_oubliette_st_1055 EXCEPT
      !["hdr"] =
        m_unlocked_headers_oubliette_upd(m_unlocked_headers_oubliette_st_1055[
          "hdr"
        ], m_unlocked_headers_oubliette_p_1055, m_unlocked_headers_oubliette_sl_1055,
        m_unlocked_headers_oubliette_nh_1055)
  ], (m_unlocked_headers_oubliette_MUTATION
    = m_unlocked_headers_oubliette_UnlockedHeaders), "unlockedUpdate")

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_inUse(m_unlocked_headers_oubliette_st_1109, m_unlocked_headers_oubliette_p_1109,
m_unlocked_headers_oubliette_sl_1109) ==
  (\E m_unlocked_headers_oubliette_u_1097 \in m_unlocked_headers_oubliette_THREAD_IDS:
      m_unlocked_headers_oubliette_sl_1109
        \in m_unlocked_headers_oubliette_st_1109["holds"][
          m_unlocked_headers_oubliette_p_1109
        ][
          m_unlocked_headers_oubliette_u_1097
        ])
    \/ (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_st_1109, m_unlocked_headers_oubliette_p_1109,
    m_unlocked_headers_oubliette_sl_1109))[
      "writer"
    ]
      /= -1

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_doExport(m_unlocked_headers_oubliette_st_2717, m_unlocked_headers_oubliette_p_2717,
m_unlocked_headers_oubliette_t_2717, m_unlocked_headers_oubliette_tok_2717, m_unlocked_headers_oubliette_hd_2717) ==
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_sl ==
    m_unlocked_headers_oubliette_tok_2717["slot"]
  IN
  LET (*
    @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
  *)
  m_unlocked_headers_oubliette_ts ==
    m_unlocked_headers_oubliette_tokState(m_unlocked_headers_oubliette_hd_2717, m_unlocked_headers_oubliette_tok_2717)
  IN
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_m ==
    m_unlocked_headers_oubliette_st_2717["mem"][
      m_unlocked_headers_oubliette_p_2717
    ][
      (m_unlocked_headers_oubliette_sl)
    ]
  IN
  IF m_unlocked_headers_oubliette_ts = m_unlocked_headers_oubliette_Ok
    /\ m_unlocked_headers_oubliette_hd_2717["state"]
      = m_unlocked_headers_oubliette_Filled
  THEN m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_crossed([
    m_unlocked_headers_oubliette_st_2717 EXCEPT
      !["exports"] =
        m_unlocked_headers_oubliette_st_2717["exports"]
          \union {(m_unlocked_headers_oubliette_m)}
  ], (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_st_2717, m_unlocked_headers_oubliette_p_2717,
  (m_unlocked_headers_oubliette_sl))), m_unlocked_headers_oubliette_tok_2717)), m_unlocked_headers_oubliette_p_2717,
  m_unlocked_headers_oubliette_t_2717, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Ok))
  ELSE IF (m_unlocked_headers_oubliette_ts
        = m_unlocked_headers_oubliette_Destroyed
      /\ m_unlocked_headers_oubliette_MUTATION
        = m_unlocked_headers_oubliette_ExportAfterDestroy)
    /\ m_unlocked_headers_oubliette_hd_2717["holders"] > 0
  THEN m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_flag([
    m_unlocked_headers_oubliette_st_2717 EXCEPT
      !["exports"] =
        m_unlocked_headers_oubliette_st_2717["exports"]
          \union {(m_unlocked_headers_oubliette_m)}
  ], TRUE, "exportDead")), m_unlocked_headers_oubliette_p_2717, m_unlocked_headers_oubliette_t_2717,
  (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Ok))
  ELSE m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2717, m_unlocked_headers_oubliette_p_2717,
  m_unlocked_headers_oubliette_t_2717, (m_unlocked_headers_oubliette_Idle), (IF m_unlocked_headers_oubliette_ts
    = m_unlocked_headers_oubliette_Ok
  THEN m_unlocked_headers_oubliette_IsEmpty
  ELSE m_unlocked_headers_oubliette_ts))

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } });
*)
m_unlocked_headers_oubliette_coreOf(m_unlocked_headers_oubliette_x_2788) ==
  CASE VariantTag(m_unlocked_headers_oubliette_x_2788) = "InCore"
      -> LET (*
        @type: (({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) => { op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } });
      *)
      __QUINT_LAMBDA24(m_unlocked_headers_oubliette_c_2783) ==
        m_unlocked_headers_oubliette_c_2783
      IN
      __QUINT_LAMBDA24((VariantGetUnsafe("InCore", m_unlocked_headers_oubliette_x_2788)))
    [] OTHER
      -> (LET (*
        @type: ((c) => { op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } });
      *)
      __QUINT_LAMBDA25(m_unlocked_headers_oubliette___2786) ==
        [op |-> m_unlocked_headers_oubliette_OFree(0),
          snap |-> m_unlocked_headers_oubliette_FREE_HEADER]
      IN
      __QUINT_LAMBDA25({}))

(*
  @type: ((Int, Int, Bool) => Bool);
*)
m_unlocked_headers_oubliette_fillWriteWith(m_unlocked_headers_oubliette_p_3526, m_unlocked_headers_oubliette_t_3526,
m_unlocked_headers_oubliette_success_3526) ==
  LET (*
    @type: (() => { tok: { creation: Int, epoch: Int, slot: Int }, written: Bool });
  *)
  m_unlocked_headers_oubliette_f ==
    m_unlocked_headers_oubliette_fillOf(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_3526
    ][
      m_unlocked_headers_oubliette_t_3526
    ])
  IN
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_sec ==
    m_unlocked_headers_oubliette_s["nextSecret"]
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st1 ==
    IF m_unlocked_headers_oubliette_success_3526
    THEN [
      [
        m_unlocked_headers_oubliette_s EXCEPT
          !["mem"] =
            m_unlocked_headers_oubliette_upd(m_unlocked_headers_oubliette_s[
              "mem"
            ], m_unlocked_headers_oubliette_p_3526, (m_unlocked_headers_oubliette_f)[
              "tok"
            ][
              "slot"
            ], (m_unlocked_headers_oubliette_sec))
      ] EXCEPT
        !["nextSecret"] = m_unlocked_headers_oubliette_sec + 1
    ]
    ELSE m_unlocked_headers_oubliette_s
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st2 ==
    IF m_unlocked_headers_oubliette_success_3526
      /\ m_unlocked_headers_oubliette_MUTATION
        = m_unlocked_headers_oubliette_BytesGenerator
    THEN [
      (m_unlocked_headers_oubliette_st1) EXCEPT
        !["heap"] =
          (m_unlocked_headers_oubliette_st1)["heap"]
            \union {(m_unlocked_headers_oubliette_sec)}
    ]
    ELSE m_unlocked_headers_oubliette_st1
  IN
  m_unlocked_headers_oubliette_t_3526
      \in m_unlocked_headers_oubliette_s["alive"][
        m_unlocked_headers_oubliette_p_3526
      ]
    /\ ~(m_unlocked_headers_oubliette_s["ended"][
      m_unlocked_headers_oubliette_p_3526
    ])
    /\ m_unlocked_headers_oubliette_isFill(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_3526
    ][
      m_unlocked_headers_oubliette_t_3526
    ])
    /\ ~((m_unlocked_headers_oubliette_f)["written"])
    /\ (~m_unlocked_headers_oubliette_success_3526
      \/ m_unlocked_headers_oubliette_canDraw(m_unlocked_headers_oubliette_s))
    /\ m_unlocked_headers_oubliette_s'
      := m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_st2), m_unlocked_headers_oubliette_p_3526,
      m_unlocked_headers_oubliette_t_3526, (m_unlocked_headers_oubliette_Fill([tok |->
          (m_unlocked_headers_oubliette_f)["tok"],
        written |-> TRUE])), (m_unlocked_headers_oubliette_Ok))

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_consumerStart(m_unlocked_headers_oubliette_p_3707, m_unlocked_headers_oubliette_t_3707) ==
  \E m_unlocked_headers_oubliette_i \in m_unlocked_headers_oubliette_SLOT_IDS:
    \E m_unlocked_headers_oubliette_o \in m_unlocked_headers_oubliette_SLOT_IDS:
      LET (*
        @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
      *)
      m_unlocked_headers_oubliette_hi ==
        m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_3707,
        m_unlocked_headers_oubliette_i)
      IN
      LET (*
        @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
      *)
      m_unlocked_headers_oubliette_ho ==
        m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_3707,
        m_unlocked_headers_oubliette_o)
      IN
      m_unlocked_headers_oubliette_t_3707
          \in m_unlocked_headers_oubliette_s["alive"][
            m_unlocked_headers_oubliette_p_3707
          ]
        /\ ~(m_unlocked_headers_oubliette_s["ended"][
          m_unlocked_headers_oubliette_p_3707
        ])
        /\ m_unlocked_headers_oubliette_s["pc"][
          m_unlocked_headers_oubliette_p_3707
        ][
          m_unlocked_headers_oubliette_t_3707
        ]
          = m_unlocked_headers_oubliette_Idle
        /\ (m_unlocked_headers_oubliette_USE_CHECK
          => m_unlocked_headers_oubliette_s["armed"][
            m_unlocked_headers_oubliette_p_3707
          ])
        /\ m_unlocked_headers_oubliette_i
          \in m_unlocked_headers_oubliette_s["holds"][
            m_unlocked_headers_oubliette_p_3707
          ][
            m_unlocked_headers_oubliette_t_3707
          ]
        /\ (m_unlocked_headers_oubliette_ho)["writer"]
          = m_unlocked_headers_oubliette_t_3707
        /\ (m_unlocked_headers_oubliette_ho)["state"]
          = m_unlocked_headers_oubliette_Filling
        /\ m_unlocked_headers_oubliette_i /= m_unlocked_headers_oubliette_o
        /\ m_unlocked_headers_oubliette_s'
          := m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_flag(m_unlocked_headers_oubliette_s,
          (~(m_unlocked_headers_oubliette_s["armed"][
            m_unlocked_headers_oubliette_p_3707
          ])), "childInherited")), m_unlocked_headers_oubliette_p_3707, m_unlocked_headers_oubliette_t_3707,
          (m_unlocked_headers_oubliette_Compute([input |->
              [slot |-> m_unlocked_headers_oubliette_i,
                epoch |-> (m_unlocked_headers_oubliette_hi)["epoch"],
                creation |-> (m_unlocked_headers_oubliette_hi)["creation"]],
            output |->
              [slot |-> m_unlocked_headers_oubliette_o,
                epoch |-> (m_unlocked_headers_oubliette_ho)["epoch"],
                creation |-> (m_unlocked_headers_oubliette_ho)["creation"]],
            frame |->
              m_unlocked_headers_oubliette_s["mem"][
                m_unlocked_headers_oubliette_p_3707
              ][
                m_unlocked_headers_oubliette_i
              ]])), (m_unlocked_headers_oubliette_Ok))

(*
  @type: ((Int, Int, Bool) => Bool);
*)
m_unlocked_headers_oubliette_consumerFinishWith(m_unlocked_headers_oubliette_p_3816,
m_unlocked_headers_oubliette_t_3816, m_unlocked_headers_oubliette_success_3816) ==
  LET (*
    @type: (() => { frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } });
  *)
  m_unlocked_headers_oubliette_c ==
    m_unlocked_headers_oubliette_computeOf(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_3816
    ][
      m_unlocked_headers_oubliette_t_3816
    ])
  IN
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_sec ==
    m_unlocked_headers_oubliette_s["nextSecret"]
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st1 ==
    IF m_unlocked_headers_oubliette_success_3816
    THEN [
      [
        m_unlocked_headers_oubliette_s EXCEPT
          !["mem"] =
            m_unlocked_headers_oubliette_upd(m_unlocked_headers_oubliette_s[
              "mem"
            ], m_unlocked_headers_oubliette_p_3816, (m_unlocked_headers_oubliette_c)[
              "output"
            ][
              "slot"
            ], (m_unlocked_headers_oubliette_sec))
      ] EXCEPT
        !["nextSecret"] = m_unlocked_headers_oubliette_sec + 1
    ]
    ELSE [
      m_unlocked_headers_oubliette_s EXCEPT
        !["mem"] =
          m_unlocked_headers_oubliette_upd(m_unlocked_headers_oubliette_s["mem"],
          m_unlocked_headers_oubliette_p_3816, (m_unlocked_headers_oubliette_c)[
            "output"
          ][
            "slot"
          ], 0)
    ]
  IN
  m_unlocked_headers_oubliette_t_3816
      \in m_unlocked_headers_oubliette_s["alive"][
        m_unlocked_headers_oubliette_p_3816
      ]
    /\ ~(m_unlocked_headers_oubliette_s["ended"][
      m_unlocked_headers_oubliette_p_3816
    ])
    /\ m_unlocked_headers_oubliette_isCompute(m_unlocked_headers_oubliette_s[
      "pc"
    ][
      m_unlocked_headers_oubliette_p_3816
    ][
      m_unlocked_headers_oubliette_t_3816
    ])
    /\ (~m_unlocked_headers_oubliette_success_3816
      \/ m_unlocked_headers_oubliette_canDraw(m_unlocked_headers_oubliette_s))
    /\ m_unlocked_headers_oubliette_s'
      := m_unlocked_headers_oubliette_go([
        (m_unlocked_headers_oubliette_st1) EXCEPT
          !["verdict"] =
            m_unlocked_headers_oubliette_upd((m_unlocked_headers_oubliette_st1)[
              "verdict"
            ], m_unlocked_headers_oubliette_p_3816, (m_unlocked_headers_oubliette_c)[
              "output"
            ][
              "slot"
            ], m_unlocked_headers_oubliette_success_3816)
      ], m_unlocked_headers_oubliette_p_3816, m_unlocked_headers_oubliette_t_3816,
      (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Ok))

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_writeChunk(m_unlocked_headers_oubliette_p_3965, m_unlocked_headers_oubliette_t_3965) ==
  LET (*
    @type: (() => { creation: Int, epoch: Int, slot: Int });
  *)
  m_unlocked_headers_oubliette_k ==
    m_unlocked_headers_oubliette_writingOf(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_3965
    ][
      m_unlocked_headers_oubliette_t_3965
    ])
  IN
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_m ==
    m_unlocked_headers_oubliette_s["mem"][m_unlocked_headers_oubliette_p_3965][
      (m_unlocked_headers_oubliette_k)["slot"]
    ]
  IN
  m_unlocked_headers_oubliette_t_3965
      \in m_unlocked_headers_oubliette_s["alive"][
        m_unlocked_headers_oubliette_p_3965
      ]
    /\ ~(m_unlocked_headers_oubliette_s["ended"][
      m_unlocked_headers_oubliette_p_3965
    ])
    /\ m_unlocked_headers_oubliette_isWriting(m_unlocked_headers_oubliette_s[
      "pc"
    ][
      m_unlocked_headers_oubliette_p_3965
    ][
      m_unlocked_headers_oubliette_t_3965
    ])
    /\ (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_3965,
    (m_unlocked_headers_oubliette_k)["slot"]))[
      "state"
    ]
      /= m_unlocked_headers_oubliette_Dead
    /\ m_unlocked_headers_oubliette_m > 0
    /\ ~(m_unlocked_headers_oubliette_m
      \in m_unlocked_headers_oubliette_s["sent"])
    /\ m_unlocked_headers_oubliette_s'
      := [
        m_unlocked_headers_oubliette_s EXCEPT
          !["sent"] =
            m_unlocked_headers_oubliette_s["sent"]
              \union {(m_unlocked_headers_oubliette_m)}
      ]

(*
  @type: ((Int) => Bool);
*)
m_unlocked_headers_oubliette_fork(m_unlocked_headers_oubliette_t_4195) ==
  m_unlocked_headers_oubliette_FORKS
    /\ m_unlocked_headers_oubliette_t_4195
      \in m_unlocked_headers_oubliette_s["alive"][0]
    /\ ~(m_unlocked_headers_oubliette_s["ended"][0])
    /\ m_unlocked_headers_oubliette_s["pc"][0][
      m_unlocked_headers_oubliette_t_4195
    ]
      = m_unlocked_headers_oubliette_Idle
    /\ m_unlocked_headers_oubliette_s["alive"][1] = {}
    /\ ~(m_unlocked_headers_oubliette_s["ended"][1])
    /\ ((m_unlocked_headers_oubliette_MUTATION
          = m_unlocked_headers_oubliette_NoAtfork
        \/ m_unlocked_headers_oubliette_MUTATION
          = m_unlocked_headers_oubliette_UnlockedHeaders)
      \/ m_unlocked_headers_oubliette_s["lock"][0] = -1)
    /\ m_unlocked_headers_oubliette_s'
      := [
        [
          [
            [
              [
                [
                  [
                    [
                      [
                        [
                          m_unlocked_headers_oubliette_s EXCEPT
                            !["hdr"] =
                              [
                                m_unlocked_headers_oubliette_s["hdr"] EXCEPT
                                  ![1] =
                                    m_unlocked_headers_oubliette_s["hdr"][0]
                              ]
                        ] EXCEPT
                          !["mem"] =
                            [
                              m_unlocked_headers_oubliette_s["mem"] EXCEPT
                                ![1] =
                                  [
                                    m_unlocked_headers_oubliette_sl_4075 \in
                                      m_unlocked_headers_oubliette_SLOT_IDS |->
                                      IF m_unlocked_headers_oubliette_BACKING
                                        = m_unlocked_headers_oubliette_Secretmem
                                      THEN -1
                                      ELSE 0
                                  ]
                            ]
                      ] EXCEPT
                        !["pc"] =
                          [
                            m_unlocked_headers_oubliette_s["pc"] EXCEPT
                              ![1] =
                                [
                                  m_unlocked_headers_oubliette_u_4091 \in
                                    m_unlocked_headers_oubliette_THREAD_IDS |->
                                    IF m_unlocked_headers_oubliette_u_4091
                                      = m_unlocked_headers_oubliette_t_4195
                                    THEN m_unlocked_headers_oubliette_Idle
                                    ELSE m_unlocked_headers_oubliette_Done
                                ]
                          ]
                    ] EXCEPT
                      !["holds"] =
                        [
                          m_unlocked_headers_oubliette_s["holds"] EXCEPT
                            ![1] =
                              [
                                m_unlocked_headers_oubliette_u_4113 \in
                                  m_unlocked_headers_oubliette_THREAD_IDS |->
                                  IF m_unlocked_headers_oubliette_u_4113
                                    = m_unlocked_headers_oubliette_t_4195
                                  THEN m_unlocked_headers_oubliette_s["holds"][
                                    0
                                  ][
                                    m_unlocked_headers_oubliette_t_4195
                                  ]
                                  ELSE {}
                              ]
                        ]
                  ] EXCEPT
                    !["lock"] =
                      [
                        m_unlocked_headers_oubliette_s["lock"] EXCEPT
                          ![1] =
                            IF m_unlocked_headers_oubliette_MUTATION
                              = m_unlocked_headers_oubliette_NoAtfork
                            THEN m_unlocked_headers_oubliette_s["lock"][0]
                            ELSE -1
                      ]
                ] EXCEPT
                  !["epochs"] =
                    [
                      m_unlocked_headers_oubliette_s["epochs"] EXCEPT
                        ![1] = m_unlocked_headers_oubliette_s["epochs"][0]
                    ]
              ] EXCEPT
                !["tokens"] =
                  [
                    m_unlocked_headers_oubliette_s["tokens"] EXCEPT
                      ![1] = m_unlocked_headers_oubliette_s["tokens"][0]
                  ]
            ] EXCEPT
              !["alive"] =
                [
                  m_unlocked_headers_oubliette_s["alive"] EXCEPT
                    ![1] = {m_unlocked_headers_oubliette_t_4195}
                ]
          ] EXCEPT
            !["armed"] =
              [ m_unlocked_headers_oubliette_s["armed"] EXCEPT ![1] = FALSE ]
        ] EXCEPT
          !["verdict"] =
            [
              m_unlocked_headers_oubliette_s["verdict"] EXCEPT
                ![1] = m_unlocked_headers_oubliette_s["verdict"][0]
            ]
      ]

(*
  @type: ((Int) => Bool);
*)
m_unlocked_headers_oubliette_rearm(m_unlocked_headers_oubliette_t_4305) ==
  m_unlocked_headers_oubliette_t_4305
      \in m_unlocked_headers_oubliette_s["alive"][1]
    /\ ~(m_unlocked_headers_oubliette_s["ended"][1])
    /\ ~(m_unlocked_headers_oubliette_s["armed"][1])
    /\ m_unlocked_headers_oubliette_s["pc"][1][
      m_unlocked_headers_oubliette_t_4305
    ]
      = m_unlocked_headers_oubliette_Idle
    /\ ((m_unlocked_headers_oubliette_MUTATION
          = m_unlocked_headers_oubliette_NoAtfork
        \/ m_unlocked_headers_oubliette_MUTATION
          = m_unlocked_headers_oubliette_UnlockedHeaders)
      \/ m_unlocked_headers_oubliette_s["lock"][1] = -1)
    /\ m_unlocked_headers_oubliette_s'
      := [
        [
          [
            [
              m_unlocked_headers_oubliette_s EXCEPT
                !["hdr"] =
                  [
                    m_unlocked_headers_oubliette_s["hdr"] EXCEPT
                      ![1] =
                        [
                          m_unlocked_headers_oubliette_sl_4265 \in
                            m_unlocked_headers_oubliette_SLOT_IDS |->
                            [
                              [
                                [
                                  (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s,
                                  1, m_unlocked_headers_oubliette_sl_4265)) EXCEPT
                                    !["state"] =
                                      m_unlocked_headers_oubliette_Free
                                ] EXCEPT
                                  !["holders"] = 0
                              ] EXCEPT
                                !["writer"] = -1
                            ]
                        ]
                  ]
            ] EXCEPT
              !["mem"] =
                [
                  m_unlocked_headers_oubliette_s["mem"] EXCEPT
                    ![1] =
                      [
                        m_unlocked_headers_oubliette_sl_4276 \in
                          m_unlocked_headers_oubliette_SLOT_IDS |->
                          0
                      ]
                ]
          ] EXCEPT
            !["holds"] =
              [
                m_unlocked_headers_oubliette_s["holds"] EXCEPT
                  ![1] =
                    [
                      m_unlocked_headers_oubliette_u_4287 \in
                        m_unlocked_headers_oubliette_THREAD_IDS |->
                        {}
                    ]
              ]
        ] EXCEPT
          !["armed"] =
            [ m_unlocked_headers_oubliette_s["armed"] EXCEPT ![1] = TRUE ]
      ]

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_exitStart(m_unlocked_headers_oubliette_p_4376, m_unlocked_headers_oubliette_t_4376) ==
  m_unlocked_headers_oubliette_EXITS
    /\ m_unlocked_headers_oubliette_t_4376
      \in m_unlocked_headers_oubliette_s["alive"][
        m_unlocked_headers_oubliette_p_4376
      ]
    /\ ~(m_unlocked_headers_oubliette_s["ended"][
      m_unlocked_headers_oubliette_p_4376
    ])
    /\ (\A m_unlocked_headers_oubliette_u_4344 \in m_unlocked_headers_oubliette_THREAD_IDS:
      CASE VariantTag(m_unlocked_headers_oubliette_s["pc"][
          m_unlocked_headers_oubliette_p_4376
        ][
          m_unlocked_headers_oubliette_u_4344
        ])
          = "Exiting"
          -> LET (*
            @type: ((Int) => Bool);
          *)
          __QUINT_LAMBDA44(m_unlocked_headers_oubliette___4339) == FALSE
          IN
          __QUINT_LAMBDA44((VariantGetUnsafe("Exiting", m_unlocked_headers_oubliette_s[
            "pc"
          ][
            m_unlocked_headers_oubliette_p_4376
          ][
            m_unlocked_headers_oubliette_u_4344
          ])))
        [] OTHER
          -> (LET (*
            @type: ((n) => Bool);
          *)
          __QUINT_LAMBDA45(m_unlocked_headers_oubliette___4342) == TRUE
          IN
          __QUINT_LAMBDA45({})))
    /\ (CASE VariantTag(m_unlocked_headers_oubliette_s["pc"][
        m_unlocked_headers_oubliette_p_4376
      ][
        m_unlocked_headers_oubliette_t_4376
      ])
        = "Idle"
        -> LET (*
          @type: (({ tag: Str }) => Bool);
        *)
        __QUINT_LAMBDA46(m_unlocked_headers_oubliette___4358) == TRUE
        IN
        __QUINT_LAMBDA46((VariantGetUnsafe("Idle", m_unlocked_headers_oubliette_s[
          "pc"
        ][
          m_unlocked_headers_oubliette_p_4376
        ][
          m_unlocked_headers_oubliette_t_4376
        ])))
      [] VariantTag(m_unlocked_headers_oubliette_s["pc"][
        m_unlocked_headers_oubliette_p_4376
      ][
        m_unlocked_headers_oubliette_t_4376
      ])
        = "InCore"
        -> LET (*
          @type: (({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) => Bool);
        *)
        __QUINT_LAMBDA47(m_unlocked_headers_oubliette___4361) == TRUE
        IN
        __QUINT_LAMBDA47((VariantGetUnsafe("InCore", m_unlocked_headers_oubliette_s[
          "pc"
        ][
          m_unlocked_headers_oubliette_p_4376
        ][
          m_unlocked_headers_oubliette_t_4376
        ])))
      [] OTHER
        -> (LET (*
          @type: ((m) => Bool);
        *)
        __QUINT_LAMBDA48(m_unlocked_headers_oubliette___4364) == FALSE
        IN
        __QUINT_LAMBDA48({})))
    /\ m_unlocked_headers_oubliette_s'
      := m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_4376,
      m_unlocked_headers_oubliette_t_4376, (m_unlocked_headers_oubliette_Exiting(0)),
      (m_unlocked_headers_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_endProcess(m_unlocked_headers_oubliette_st_1321, m_unlocked_headers_oubliette_p_1321) ==
  LET (*
    @type: (() => Set(Int));
  *)
  m_unlocked_headers_oubliette_left ==
    {
      m_unlocked_headers_oubliette_x_1212 \in
        {
          (m_unlocked_headers_oubliette_st_1321["mem"][
            m_unlocked_headers_oubliette_p_1321
          ][
            m_unlocked_headers_oubliette_sl_1206
          ]):
            m_unlocked_headers_oubliette_sl_1206 \in
              m_unlocked_headers_oubliette_SLOT_IDS
        }:
        m_unlocked_headers_oubliette_x_1212 > 0
    }
  IN
  LET (*
    @type: (() => Set(Int));
  *)
  m_unlocked_headers_oubliette_frames ==
    {
      m_unlocked_headers_oubliette_x_1251 \in
        {
          (CASE VariantTag(m_unlocked_headers_oubliette_st_1321["pc"][
              m_unlocked_headers_oubliette_p_1321
            ][
              m_unlocked_headers_oubliette_t_1245
            ])
              = "Compute"
              -> LET (*
                @type: (({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) => Int);
              *)
              __QUINT_LAMBDA53(m_unlocked_headers_oubliette_c_1240) ==
                m_unlocked_headers_oubliette_c_1240["frame"]
              IN
              __QUINT_LAMBDA53((VariantGetUnsafe("Compute", m_unlocked_headers_oubliette_st_1321[
                "pc"
              ][
                m_unlocked_headers_oubliette_p_1321
              ][
                m_unlocked_headers_oubliette_t_1245
              ])))
            [] OTHER
              -> (LET (*
                @type: ((q) => Int);
              *)
              __QUINT_LAMBDA54(m_unlocked_headers_oubliette___1243) == 0
              IN
              __QUINT_LAMBDA54({}))):
            m_unlocked_headers_oubliette_t_1245 \in
              {
                m_unlocked_headers_oubliette_t_1224 \in
                  m_unlocked_headers_oubliette_THREAD_IDS:
                  m_unlocked_headers_oubliette_t_1224
                    \in m_unlocked_headers_oubliette_st_1321["alive"][
                      m_unlocked_headers_oubliette_p_1321
                    ]
              }
        }:
        m_unlocked_headers_oubliette_x_1251 > 0
    }
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_gone ==
    [
      [
        [
          [
            m_unlocked_headers_oubliette_st_1321 EXCEPT
              !["alive"] =
                [
                  m_unlocked_headers_oubliette_st_1321["alive"] EXCEPT
                    ![m_unlocked_headers_oubliette_p_1321] = {}
                ]
          ] EXCEPT
            !["ended"] =
              [
                m_unlocked_headers_oubliette_st_1321["ended"] EXCEPT
                  ![m_unlocked_headers_oubliette_p_1321] = TRUE
              ]
        ] EXCEPT
          !["pc"] =
            [
              m_unlocked_headers_oubliette_st_1321["pc"] EXCEPT
                ![m_unlocked_headers_oubliette_p_1321] =
                  [
                    m_unlocked_headers_oubliette_t_1276 \in
                      m_unlocked_headers_oubliette_THREAD_IDS |->
                      m_unlocked_headers_oubliette_Done
                  ]
            ]
      ] EXCEPT
        !["mem"] =
          [
            m_unlocked_headers_oubliette_st_1321["mem"] EXCEPT
              ![m_unlocked_headers_oubliette_p_1321] =
                [
                  m_unlocked_headers_oubliette_sl_1287 \in
                    m_unlocked_headers_oubliette_SLOT_IDS |->
                    0
                ]
          ]
    ]
  IN
  IF m_unlocked_headers_oubliette_BACKING
    = m_unlocked_headers_oubliette_Secretmem
  THEN [
    (m_unlocked_headers_oubliette_gone) EXCEPT
      !["erased"] =
        (m_unlocked_headers_oubliette_gone)["erased"]
          \union m_unlocked_headers_oubliette_left
  ]
  ELSE [
    (m_unlocked_headers_oubliette_gone) EXCEPT
      !["residue"] =
        ((m_unlocked_headers_oubliette_gone)["residue"]
          \union m_unlocked_headers_oubliette_left)
          \union m_unlocked_headers_oubliette_frames
  ]

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_epochsUnique ==
  \A m_unlocked_headers_oubliette_p_4753 \in m_unlocked_headers_oubliette_PROCS:
    m_unlocked_headers_oubliette_s["armed"][m_unlocked_headers_oubliette_p_4753]
      => (\A m_unlocked_headers_oubliette_a_4750 \in m_unlocked_headers_oubliette_SLOT_IDS:
        \A m_unlocked_headers_oubliette_b_4748 \in m_unlocked_headers_oubliette_SLOT_IDS:
          (m_unlocked_headers_oubliette_a_4750
                /= m_unlocked_headers_oubliette_b_4748
              /\ (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s,
              m_unlocked_headers_oubliette_p_4753, m_unlocked_headers_oubliette_a_4750))[
                "state"
              ]
                /= m_unlocked_headers_oubliette_Free)
            /\ (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_4753,
            m_unlocked_headers_oubliette_b_4748))[
              "state"
            ]
              /= m_unlocked_headers_oubliette_Free
            => (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_4753,
            m_unlocked_headers_oubliette_a_4750))[
              "epoch"
            ]
              /= (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s,
              m_unlocked_headers_oubliette_p_4753, m_unlocked_headers_oubliette_b_4748))[
                "epoch"
              ])

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_filledNotZero ==
  \A m_unlocked_headers_oubliette_p_4807 \in m_unlocked_headers_oubliette_PROCS:
    m_unlocked_headers_oubliette_s["armed"][m_unlocked_headers_oubliette_p_4807]
      /\ ~(m_unlocked_headers_oubliette_s["ended"][
        m_unlocked_headers_oubliette_p_4807
      ])
      => (\A m_unlocked_headers_oubliette_sl_4804 \in m_unlocked_headers_oubliette_SLOT_IDS:
        (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_4807,
        m_unlocked_headers_oubliette_sl_4804))[
          "state"
        ]
          = m_unlocked_headers_oubliette_Filled
          => m_unlocked_headers_oubliette_s["mem"][
            m_unlocked_headers_oubliette_p_4807
          ][
            m_unlocked_headers_oubliette_sl_4804
          ]
            > 0)

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int) => Set(Int));
*)
m_unlocked_headers_oubliette_memSecrets(m_unlocked_headers_oubliette_st_1144, m_unlocked_headers_oubliette_p_1144) ==
  {
    m_unlocked_headers_oubliette_x_1142 \in
      {
        (m_unlocked_headers_oubliette_st_1144["mem"][
          m_unlocked_headers_oubliette_p_1144
        ][
          m_unlocked_headers_oubliette_sl_1136
        ]):
          m_unlocked_headers_oubliette_sl_1136 \in
            m_unlocked_headers_oubliette_SLOT_IDS
      }:
      m_unlocked_headers_oubliette_x_1142 > 0
  }

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int) => Set(Int));
*)
m_unlocked_headers_oubliette_frameSecrets(m_unlocked_headers_oubliette_st_1190, m_unlocked_headers_oubliette_p_1190) ==
  {
    m_unlocked_headers_oubliette_x_1188 \in
      {
        (CASE VariantTag(m_unlocked_headers_oubliette_st_1190["pc"][
            m_unlocked_headers_oubliette_p_1190
          ][
            m_unlocked_headers_oubliette_t_1182
          ])
            = "Compute"
            -> LET (*
              @type: (({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) => Int);
            *)
            __QUINT_LAMBDA55(m_unlocked_headers_oubliette_c_1177) ==
              m_unlocked_headers_oubliette_c_1177["frame"]
            IN
            __QUINT_LAMBDA55((VariantGetUnsafe("Compute", m_unlocked_headers_oubliette_st_1190[
              "pc"
            ][
              m_unlocked_headers_oubliette_p_1190
            ][
              m_unlocked_headers_oubliette_t_1182
            ])))
          [] OTHER
            -> (LET (*
              @type: ((r) => Int);
            *)
            __QUINT_LAMBDA56(m_unlocked_headers_oubliette___1180) == 0
            IN
            __QUINT_LAMBDA56({}))):
          m_unlocked_headers_oubliette_t_1182 \in
            {
              m_unlocked_headers_oubliette_t_1161 \in
                m_unlocked_headers_oubliette_THREAD_IDS:
                m_unlocked_headers_oubliette_t_1161
                  \in m_unlocked_headers_oubliette_st_1190["alive"][
                    m_unlocked_headers_oubliette_p_1190
                  ]
            }
      }:
      m_unlocked_headers_oubliette_x_1188 > 0
  }

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_noReleaseUnderflow ==
  ~("underflow" \in m_unlocked_headers_oubliette_s["bad"])
    /\ (\A m_unlocked_headers_oubliette_p_4961 \in m_unlocked_headers_oubliette_PROCS:
      m_unlocked_headers_oubliette_s["armed"][
          m_unlocked_headers_oubliette_p_4961
        ]
        /\ ~(m_unlocked_headers_oubliette_s["ended"][
          m_unlocked_headers_oubliette_p_4961
        ])
        => (\A m_unlocked_headers_oubliette_sl_4958 \in m_unlocked_headers_oubliette_SLOT_IDS:
          (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_4961,
          m_unlocked_headers_oubliette_sl_4958))[
            "holders"
          ]
            = (LET (*
              @type: ((Int, Int) => Int);
            *)
            __QUINT_LAMBDA57(m_unlocked_headers_oubliette_n_4955, m_unlocked_headers_oubliette_t_4955) ==
              IF m_unlocked_headers_oubliette_sl_4958
                \in m_unlocked_headers_oubliette_s["holds"][
                  m_unlocked_headers_oubliette_p_4961
                ][
                  m_unlocked_headers_oubliette_t_4955
                ]
              THEN m_unlocked_headers_oubliette_n_4955 + 1
              ELSE m_unlocked_headers_oubliette_n_4955
            IN
            ApaFoldSet(__QUINT_LAMBDA57, 0, (m_unlocked_headers_oubliette_THREAD_IDS)))))

(*
  @type: (() => Bool);
*)
q_init == m_unlocked_headers_oubliette_init

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_unlockIn(m_unlocked_headers_oubliette_st_1119, m_unlocked_headers_oubliette_p_1119) ==
  m_unlocked_headers_oubliette_unlock(m_unlocked_headers_oubliette_st_1119, m_unlocked_headers_oubliette_p_1119)

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_doCreate(m_unlocked_headers_oubliette_st_1871, m_unlocked_headers_oubliette_p_1871,
m_unlocked_headers_oubliette_t_1871, m_unlocked_headers_oubliette_sl_1871) ==
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_e ==
    IF m_unlocked_headers_oubliette_MUTATION
      = m_unlocked_headers_oubliette_EpochReuse
    THEN m_unlocked_headers_oubliette_sl_1871 + 1
    ELSE m_unlocked_headers_oubliette_st_1871["epochs"][
      m_unlocked_headers_oubliette_p_1871
    ]
  IN
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_c ==
    m_unlocked_headers_oubliette_st_1871["nextCreation"]
  IN
  LET (*
    @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
  *)
  m_unlocked_headers_oubliette_nh ==
    [state |-> m_unlocked_headers_oubliette_Empty,
      holders |-> 0,
      writer |-> -1,
      epoch |-> m_unlocked_headers_oubliette_e,
      creation |-> m_unlocked_headers_oubliette_c]
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st1 ==
    m_unlocked_headers_oubliette_writeHdr(m_unlocked_headers_oubliette_st_1871, m_unlocked_headers_oubliette_p_1871,
    m_unlocked_headers_oubliette_sl_1871, (m_unlocked_headers_oubliette_nh), m_unlocked_headers_oubliette_t_1871)
  IN
  m_unlocked_headers_oubliette_go([
    [
      [
        (m_unlocked_headers_oubliette_st1) EXCEPT
          !["epochs"] =
            [
              (m_unlocked_headers_oubliette_st1)["epochs"] EXCEPT
                ![m_unlocked_headers_oubliette_p_1871] =
                  (m_unlocked_headers_oubliette_st1)["epochs"][
                    m_unlocked_headers_oubliette_p_1871
                  ]
                    + 1
            ]
      ] EXCEPT
        !["nextCreation"] = m_unlocked_headers_oubliette_c + 1
    ] EXCEPT
      !["tokens"] =
        [
          (m_unlocked_headers_oubliette_st1)["tokens"] EXCEPT
            ![m_unlocked_headers_oubliette_p_1871] =
              (m_unlocked_headers_oubliette_st1)["tokens"][
                m_unlocked_headers_oubliette_p_1871
              ]
                \union {[slot |-> m_unlocked_headers_oubliette_sl_1871,
                  epoch |-> m_unlocked_headers_oubliette_e,
                  creation |-> m_unlocked_headers_oubliette_c]}
        ]
  ], m_unlocked_headers_oubliette_p_1871, m_unlocked_headers_oubliette_t_1871, (m_unlocked_headers_oubliette_Idle),
  (m_unlocked_headers_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_doAcquire(m_unlocked_headers_oubliette_st_2049, m_unlocked_headers_oubliette_p_2049,
m_unlocked_headers_oubliette_t_2049, m_unlocked_headers_oubliette_tok_2049, m_unlocked_headers_oubliette_hd_2049) ==
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_sl ==
    m_unlocked_headers_oubliette_tok_2049["slot"]
  IN
  LET (*
    @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
  *)
  m_unlocked_headers_oubliette_ts ==
    m_unlocked_headers_oubliette_tokState(m_unlocked_headers_oubliette_hd_2049, m_unlocked_headers_oubliette_tok_2049)
  IN
  IF m_unlocked_headers_oubliette_st_2049["closing"][
    m_unlocked_headers_oubliette_p_2049
  ]
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2049, m_unlocked_headers_oubliette_p_2049,
  m_unlocked_headers_oubliette_t_2049, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Closing))
  ELSE IF m_unlocked_headers_oubliette_ts /= m_unlocked_headers_oubliette_Ok
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2049, m_unlocked_headers_oubliette_p_2049,
  m_unlocked_headers_oubliette_t_2049, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_ts))
  ELSE IF m_unlocked_headers_oubliette_hd_2049["state"]
    /= m_unlocked_headers_oubliette_Filled
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2049, m_unlocked_headers_oubliette_p_2049,
  m_unlocked_headers_oubliette_t_2049, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_IsEmpty))
  ELSE IF m_unlocked_headers_oubliette_sl
    \in m_unlocked_headers_oubliette_st_2049["holds"][
      m_unlocked_headers_oubliette_p_2049
    ][
      m_unlocked_headers_oubliette_t_2049
    ]
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2049, m_unlocked_headers_oubliette_p_2049,
  m_unlocked_headers_oubliette_t_2049, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Busy))
  ELSE LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st1 ==
    m_unlocked_headers_oubliette_crossed(m_unlocked_headers_oubliette_st_2049, (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_st_2049,
    m_unlocked_headers_oubliette_p_2049, (m_unlocked_headers_oubliette_sl))), m_unlocked_headers_oubliette_tok_2049)
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st2 ==
    m_unlocked_headers_oubliette_writeHdr((m_unlocked_headers_oubliette_st1), m_unlocked_headers_oubliette_p_2049,
    (m_unlocked_headers_oubliette_sl), [
      m_unlocked_headers_oubliette_hd_2049 EXCEPT
        !["holders"] = m_unlocked_headers_oubliette_hd_2049["holders"] + 1
    ], m_unlocked_headers_oubliette_t_2049)
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st3 ==
    m_unlocked_headers_oubliette_flag((m_unlocked_headers_oubliette_st2), ((m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_st_2049,
    m_unlocked_headers_oubliette_p_2049, (m_unlocked_headers_oubliette_sl)))[
      "state"
    ]
      /= m_unlocked_headers_oubliette_Filled), "emptyUsed")
  IN
  m_unlocked_headers_oubliette_go([
    (m_unlocked_headers_oubliette_st3) EXCEPT
      !["holds"] =
        m_unlocked_headers_oubliette_upd((m_unlocked_headers_oubliette_st3)[
          "holds"
        ], m_unlocked_headers_oubliette_p_2049, m_unlocked_headers_oubliette_t_2049,
        ((m_unlocked_headers_oubliette_st3)["holds"][
          m_unlocked_headers_oubliette_p_2049
        ][
          m_unlocked_headers_oubliette_t_2049
        ]
          \union {(m_unlocked_headers_oubliette_sl)}))
  ], m_unlocked_headers_oubliette_p_2049, m_unlocked_headers_oubliette_t_2049, (m_unlocked_headers_oubliette_Idle),
  (m_unlocked_headers_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_doStartWrite(m_unlocked_headers_oubliette_st_2165, m_unlocked_headers_oubliette_p_2165,
m_unlocked_headers_oubliette_t_2165, m_unlocked_headers_oubliette_tok_2165, m_unlocked_headers_oubliette_hd_2165,
m_unlocked_headers_oubliette_nextPc_2165) ==
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_sl ==
    m_unlocked_headers_oubliette_tok_2165["slot"]
  IN
  LET (*
    @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
  *)
  m_unlocked_headers_oubliette_ts ==
    m_unlocked_headers_oubliette_tokState(m_unlocked_headers_oubliette_hd_2165, m_unlocked_headers_oubliette_tok_2165)
  IN
  IF m_unlocked_headers_oubliette_st_2165["closing"][
    m_unlocked_headers_oubliette_p_2165
  ]
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2165, m_unlocked_headers_oubliette_p_2165,
  m_unlocked_headers_oubliette_t_2165, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Closing))
  ELSE IF m_unlocked_headers_oubliette_ts /= m_unlocked_headers_oubliette_Ok
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2165, m_unlocked_headers_oubliette_p_2165,
  m_unlocked_headers_oubliette_t_2165, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_ts))
  ELSE IF m_unlocked_headers_oubliette_hd_2165["state"]
    = m_unlocked_headers_oubliette_Filled
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2165, m_unlocked_headers_oubliette_p_2165,
  m_unlocked_headers_oubliette_t_2165, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_AlreadyFilled))
  ELSE IF m_unlocked_headers_oubliette_hd_2165["state"]
      /= m_unlocked_headers_oubliette_Empty
    \/ m_unlocked_headers_oubliette_hd_2165["writer"] /= -1
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2165, m_unlocked_headers_oubliette_p_2165,
  m_unlocked_headers_oubliette_t_2165, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Busy))
  ELSE LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st1 ==
    m_unlocked_headers_oubliette_crossed(m_unlocked_headers_oubliette_st_2165, (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_st_2165,
    m_unlocked_headers_oubliette_p_2165, (m_unlocked_headers_oubliette_sl))), m_unlocked_headers_oubliette_tok_2165)
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st2 ==
    [
      (m_unlocked_headers_oubliette_st1) EXCEPT
        !["verdict"] =
          m_unlocked_headers_oubliette_upd((m_unlocked_headers_oubliette_st1)[
            "verdict"
          ], m_unlocked_headers_oubliette_p_2165, (m_unlocked_headers_oubliette_sl),
          FALSE)
    ]
  IN
  m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_writeHdr((m_unlocked_headers_oubliette_st2),
  m_unlocked_headers_oubliette_p_2165, (m_unlocked_headers_oubliette_sl), [
    [
      m_unlocked_headers_oubliette_hd_2165 EXCEPT
        !["state"] = m_unlocked_headers_oubliette_Filling
    ] EXCEPT
      !["writer"] = m_unlocked_headers_oubliette_t_2165
  ], m_unlocked_headers_oubliette_t_2165)), m_unlocked_headers_oubliette_p_2165,
  m_unlocked_headers_oubliette_t_2165, m_unlocked_headers_oubliette_nextPc_2165,
  (m_unlocked_headers_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, Int, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_toWiper(m_unlocked_headers_oubliette_st_1915, m_unlocked_headers_oubliette_p_1915,
m_unlocked_headers_oubliette_t_1915, m_unlocked_headers_oubliette_sl_1915, m_unlocked_headers_oubliette_hd_1915) ==
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st1 ==
    m_unlocked_headers_oubliette_writeHdr(m_unlocked_headers_oubliette_st_1915, m_unlocked_headers_oubliette_p_1915,
    m_unlocked_headers_oubliette_sl_1915, [
      [
        [
          m_unlocked_headers_oubliette_hd_1915 EXCEPT
            !["state"] = m_unlocked_headers_oubliette_Wiping
        ] EXCEPT
          !["holders"] = 0
      ] EXCEPT
        !["writer"] = -1
    ], m_unlocked_headers_oubliette_t_1915)
  IN
  m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_st1), m_unlocked_headers_oubliette_p_1915,
  m_unlocked_headers_oubliette_t_1915, (m_unlocked_headers_oubliette_Wipe([slot |->
      m_unlocked_headers_oubliette_sl_1915,
    creation |-> m_unlocked_headers_oubliette_hd_1915["creation"]])), (m_unlocked_headers_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, Int, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_doFree(m_unlocked_headers_oubliette_st_2751, m_unlocked_headers_oubliette_p_2751,
m_unlocked_headers_oubliette_t_2751, m_unlocked_headers_oubliette_sl_2751, m_unlocked_headers_oubliette_hd_2751) ==
  m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_writeHdr(m_unlocked_headers_oubliette_st_2751,
  m_unlocked_headers_oubliette_p_2751, m_unlocked_headers_oubliette_sl_2751, [
    [
      [
        m_unlocked_headers_oubliette_hd_2751 EXCEPT
          !["state"] = m_unlocked_headers_oubliette_Free
      ] EXCEPT
        !["holders"] = 0
    ] EXCEPT
      !["writer"] = -1
  ], m_unlocked_headers_oubliette_t_2751)), m_unlocked_headers_oubliette_p_2751,
  m_unlocked_headers_oubliette_t_2751, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Ok))

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_wipe(m_unlocked_headers_oubliette_p_3375, m_unlocked_headers_oubliette_t_3375) ==
  LET (*
    @type: (() => { creation: Int, slot: Int });
  *)
  m_unlocked_headers_oubliette_w ==
    m_unlocked_headers_oubliette_wipeOf(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_3375
    ][
      m_unlocked_headers_oubliette_t_3375
    ])
  IN
  LET (*
    @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
  *)
  m_unlocked_headers_oubliette_cur ==
    m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_3375,
    (m_unlocked_headers_oubliette_w)["slot"])
  IN
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_m ==
    m_unlocked_headers_oubliette_s["mem"][m_unlocked_headers_oubliette_p_3375][
      (m_unlocked_headers_oubliette_w)["slot"]
    ]
  IN
  m_unlocked_headers_oubliette_t_3375
      \in m_unlocked_headers_oubliette_s["alive"][
        m_unlocked_headers_oubliette_p_3375
      ]
    /\ ~(m_unlocked_headers_oubliette_s["ended"][
      m_unlocked_headers_oubliette_p_3375
    ])
    /\ m_unlocked_headers_oubliette_isWipe(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_3375
    ][
      m_unlocked_headers_oubliette_t_3375
    ])
    /\ (m_unlocked_headers_oubliette_w)["creation"] /= -2
    /\ (LET (*
      @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
    *)
    m_unlocked_headers_oubliette_st1 ==
      m_unlocked_headers_oubliette_flag((m_unlocked_headers_oubliette_flag(m_unlocked_headers_oubliette_s,
      (m_unlocked_headers_oubliette_inUse(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_3375,
      (m_unlocked_headers_oubliette_w)["slot"])), "wipedUnderHolder")), ((m_unlocked_headers_oubliette_cur)[
        "creation"
      ]
        /= (m_unlocked_headers_oubliette_w)["creation"]), "crossedToken")
    IN
    m_unlocked_headers_oubliette_s'
      := m_unlocked_headers_oubliette_go([
        [
          (m_unlocked_headers_oubliette_st1) EXCEPT
            !["mem"] =
              m_unlocked_headers_oubliette_upd((m_unlocked_headers_oubliette_st1)[
                "mem"
              ], m_unlocked_headers_oubliette_p_3375, (m_unlocked_headers_oubliette_w)[
                "slot"
              ], 0)
        ] EXCEPT
          !["erased"] =
            IF m_unlocked_headers_oubliette_m > 0
            THEN (m_unlocked_headers_oubliette_st1)["erased"]
              \union {(m_unlocked_headers_oubliette_m)}
            ELSE (m_unlocked_headers_oubliette_st1)["erased"]
      ], m_unlocked_headers_oubliette_p_3375, m_unlocked_headers_oubliette_t_3375,
      (m_unlocked_headers_oubliette_Wipe([slot |->
          (m_unlocked_headers_oubliette_w)["slot"],
        creation |-> -2])), (m_unlocked_headers_oubliette_Ok)))

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_fillWrite(m_unlocked_headers_oubliette_p_3543, m_unlocked_headers_oubliette_t_3543) ==
  \E m_unlocked_headers_oubliette_success \in { TRUE, FALSE }:
    m_unlocked_headers_oubliette_fillWriteWith(m_unlocked_headers_oubliette_p_3543,
    m_unlocked_headers_oubliette_t_3543, m_unlocked_headers_oubliette_success)

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_consumerFinish(m_unlocked_headers_oubliette_p_3833,
m_unlocked_headers_oubliette_t_3833) ==
  \E m_unlocked_headers_oubliette_success \in { TRUE, FALSE }:
    m_unlocked_headers_oubliette_consumerFinishWith(m_unlocked_headers_oubliette_p_3833,
    m_unlocked_headers_oubliette_t_3833, m_unlocked_headers_oubliette_success)

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_exitStep(m_unlocked_headers_oubliette_p_4640, m_unlocked_headers_oubliette_t_4640) ==
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_k ==
    m_unlocked_headers_oubliette_exitingOf(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_4640
    ][
      m_unlocked_headers_oubliette_t_4640
    ])
  IN
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_owner ==
    m_unlocked_headers_oubliette_s["lock"][m_unlocked_headers_oubliette_p_4640]
  IN
  LET (*
    @type: (() => Set(Int));
  *)
  m_unlocked_headers_oubliette_unheld ==
    {
      m_unlocked_headers_oubliette_sl_4418 \in
        m_unlocked_headers_oubliette_SLOT_IDS:
        (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_4640,
          m_unlocked_headers_oubliette_sl_4418))[
            "holders"
          ]
            = 0
          /\ (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_4640,
          m_unlocked_headers_oubliette_sl_4418))[
            "writer"
          ]
            = -1
    }
  IN
  LET (*
    @type: (() => Set(Int));
  *)
  m_unlocked_headers_oubliette_held ==
    m_unlocked_headers_oubliette_SLOT_IDS \ m_unlocked_headers_oubliette_unheld
  IN
  LET (*
    @type: (() => Set(Int));
  *)
  m_unlocked_headers_oubliette_wipedSecrets ==
    {
      m_unlocked_headers_oubliette_x_4440 \in
        {
          (m_unlocked_headers_oubliette_s["mem"][
            m_unlocked_headers_oubliette_p_4640
          ][
            m_unlocked_headers_oubliette_sl_4434
          ]):
            m_unlocked_headers_oubliette_sl_4434 \in
              m_unlocked_headers_oubliette_unheld
        }:
        m_unlocked_headers_oubliette_x_4440 > 0
    }
  IN
  LET (*
    @type: (() => Set(Int));
  *)
  m_unlocked_headers_oubliette_heldSecrets ==
    {
      m_unlocked_headers_oubliette_x_4458 \in
        {
          (m_unlocked_headers_oubliette_s["mem"][
            m_unlocked_headers_oubliette_p_4640
          ][
            m_unlocked_headers_oubliette_sl_4452
          ]):
            m_unlocked_headers_oubliette_sl_4452 \in
              m_unlocked_headers_oubliette_held
        }:
        m_unlocked_headers_oubliette_x_4458 > 0
    }
  IN
  m_unlocked_headers_oubliette_t_4640
      \in m_unlocked_headers_oubliette_s["alive"][
        m_unlocked_headers_oubliette_p_4640
      ]
    /\ ~(m_unlocked_headers_oubliette_s["ended"][
      m_unlocked_headers_oubliette_p_4640
    ])
    /\ m_unlocked_headers_oubliette_isExiting(m_unlocked_headers_oubliette_s[
      "pc"
    ][
      m_unlocked_headers_oubliette_p_4640
    ][
      m_unlocked_headers_oubliette_t_4640
    ])
    /\ (IF m_unlocked_headers_oubliette_k = 0
    THEN m_unlocked_headers_oubliette_s'
      := m_unlocked_headers_oubliette_go([
        m_unlocked_headers_oubliette_s EXCEPT
          !["closing"] =
            [
              m_unlocked_headers_oubliette_s["closing"] EXCEPT
                ![m_unlocked_headers_oubliette_p_4640] = TRUE
            ]
      ], m_unlocked_headers_oubliette_p_4640, m_unlocked_headers_oubliette_t_4640,
      (m_unlocked_headers_oubliette_Exiting(1)), (m_unlocked_headers_oubliette_Ok))
    ELSE IF m_unlocked_headers_oubliette_k = 1
    THEN IF m_unlocked_headers_oubliette_owner = -1
      \/ m_unlocked_headers_oubliette_MUTATION
        = m_unlocked_headers_oubliette_UnlockedHeaders
    THEN m_unlocked_headers_oubliette_s'
      := m_unlocked_headers_oubliette_go([
        m_unlocked_headers_oubliette_s EXCEPT
          !["lock"] =
            [
              m_unlocked_headers_oubliette_s["lock"] EXCEPT
                ![m_unlocked_headers_oubliette_p_4640] =
                  m_unlocked_headers_oubliette_t_4640
            ]
      ], m_unlocked_headers_oubliette_p_4640, m_unlocked_headers_oubliette_t_4640,
      (m_unlocked_headers_oubliette_Exiting(2)), (m_unlocked_headers_oubliette_Ok))
    ELSE IF m_unlocked_headers_oubliette_MUTATION
      = m_unlocked_headers_oubliette_BlockingExitLock
    THEN m_unlocked_headers_oubliette_owner
        = m_unlocked_headers_oubliette_t_4640
      /\ m_unlocked_headers_oubliette_s'
        := m_unlocked_headers_oubliette_flag(m_unlocked_headers_oubliette_s, TRUE,
        "selfDeadlock")
    ELSE IF m_unlocked_headers_oubliette_s["trylocks"][
      m_unlocked_headers_oubliette_p_4640
    ]
      + 1
      >= m_unlocked_headers_oubliette_MAX_TRYLOCK
    THEN m_unlocked_headers_oubliette_s'
      := m_unlocked_headers_oubliette_endProcess([
        m_unlocked_headers_oubliette_s EXCEPT
          !["exitFailed"] = TRUE
      ], m_unlocked_headers_oubliette_p_4640)
    ELSE m_unlocked_headers_oubliette_s'
      := [
        m_unlocked_headers_oubliette_s EXCEPT
          !["trylocks"] =
            [
              m_unlocked_headers_oubliette_s["trylocks"] EXCEPT
                ![m_unlocked_headers_oubliette_p_4640] =
                  m_unlocked_headers_oubliette_s["trylocks"][
                    m_unlocked_headers_oubliette_p_4640
                  ]
                    + 1
            ]
      ]
    ELSE m_unlocked_headers_oubliette_s'
      := m_unlocked_headers_oubliette_endProcess([
        [
          [
            [
              m_unlocked_headers_oubliette_s EXCEPT
                !["mem"] =
                  [
                    m_unlocked_headers_oubliette_s["mem"] EXCEPT
                      ![m_unlocked_headers_oubliette_p_4640] =
                        [
                          m_unlocked_headers_oubliette_sl_4599 \in
                            m_unlocked_headers_oubliette_SLOT_IDS |->
                            IF m_unlocked_headers_oubliette_sl_4599
                              \in m_unlocked_headers_oubliette_unheld
                            THEN 0
                            ELSE m_unlocked_headers_oubliette_s["mem"][
                              m_unlocked_headers_oubliette_p_4640
                            ][
                              m_unlocked_headers_oubliette_sl_4599
                            ]
                        ]
                  ]
            ] EXCEPT
              !["erased"] =
                m_unlocked_headers_oubliette_s["erased"]
                  \union m_unlocked_headers_oubliette_wipedSecrets
          ] EXCEPT
            !["reported"] =
              m_unlocked_headers_oubliette_s["reported"]
                \union m_unlocked_headers_oubliette_heldSecrets
        ] EXCEPT
          !["lock"] =
            [
              m_unlocked_headers_oubliette_s["lock"] EXCEPT
                ![m_unlocked_headers_oubliette_p_4640] = -1
            ]
      ], m_unlocked_headers_oubliette_p_4640))

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_erasure ==
  \A m_unlocked_headers_oubliette_p_4852 \in m_unlocked_headers_oubliette_PROCS:
    ~(m_unlocked_headers_oubliette_s["ended"][
      m_unlocked_headers_oubliette_p_4852
    ])
      => m_unlocked_headers_oubliette_s["erased"]
        \intersect (m_unlocked_headers_oubliette_memSecrets(m_unlocked_headers_oubliette_s,
        m_unlocked_headers_oubliette_p_4852)
          \union m_unlocked_headers_oubliette_frameSecrets(m_unlocked_headers_oubliette_s,
          m_unlocked_headers_oubliette_p_4852))
        = {}

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_doRelease(m_unlocked_headers_oubliette_st_2310, m_unlocked_headers_oubliette_p_2310,
m_unlocked_headers_oubliette_t_2310, m_unlocked_headers_oubliette_tok_2310, m_unlocked_headers_oubliette_hd_2310) ==
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_sl ==
    m_unlocked_headers_oubliette_tok_2310["slot"]
  IN
  IF m_unlocked_headers_oubliette_tokState(m_unlocked_headers_oubliette_hd_2310,
  m_unlocked_headers_oubliette_tok_2310)
    = m_unlocked_headers_oubliette_Stale
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2310, m_unlocked_headers_oubliette_p_2310,
  m_unlocked_headers_oubliette_t_2310, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Stale))
  ELSE IF ~(m_unlocked_headers_oubliette_sl
      \in m_unlocked_headers_oubliette_st_2310["holds"][
        m_unlocked_headers_oubliette_p_2310
      ][
        m_unlocked_headers_oubliette_t_2310
      ])
    /\ m_unlocked_headers_oubliette_MUTATION
      /= m_unlocked_headers_oubliette_DoubleRelease
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2310, m_unlocked_headers_oubliette_p_2310,
  m_unlocked_headers_oubliette_t_2310, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_NoHolder))
  ELSE IF m_unlocked_headers_oubliette_hd_2310["holders"] = 0
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2310, m_unlocked_headers_oubliette_p_2310,
  m_unlocked_headers_oubliette_t_2310, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_NoHolder))
  ELSE LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_n ==
    m_unlocked_headers_oubliette_hd_2310["holders"] - 1
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st1 ==
    m_unlocked_headers_oubliette_flag((m_unlocked_headers_oubliette_crossed(m_unlocked_headers_oubliette_st_2310,
    (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_st_2310, m_unlocked_headers_oubliette_p_2310,
    (m_unlocked_headers_oubliette_sl))), m_unlocked_headers_oubliette_tok_2310)),
    (m_unlocked_headers_oubliette_n < 0), "underflow")
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st2 ==
    [
      (m_unlocked_headers_oubliette_st1) EXCEPT
        !["holds"] =
          m_unlocked_headers_oubliette_upd((m_unlocked_headers_oubliette_st1)[
            "holds"
          ], m_unlocked_headers_oubliette_p_2310, m_unlocked_headers_oubliette_t_2310,
          ((m_unlocked_headers_oubliette_st1)["holds"][
            m_unlocked_headers_oubliette_p_2310
          ][
            m_unlocked_headers_oubliette_t_2310
          ]
            \ {(m_unlocked_headers_oubliette_sl)}))
    ]
  IN
  IF (m_unlocked_headers_oubliette_hd_2310["state"]
        = m_unlocked_headers_oubliette_Dead
      /\ m_unlocked_headers_oubliette_n = 0)
    /\ m_unlocked_headers_oubliette_hd_2310["writer"] = -1
  THEN m_unlocked_headers_oubliette_toWiper((m_unlocked_headers_oubliette_st2), m_unlocked_headers_oubliette_p_2310,
  m_unlocked_headers_oubliette_t_2310, (m_unlocked_headers_oubliette_sl), [
    m_unlocked_headers_oubliette_hd_2310 EXCEPT
      !["holders"] = 0
  ])
  ELSE m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_writeHdr((m_unlocked_headers_oubliette_st2),
  m_unlocked_headers_oubliette_p_2310, (m_unlocked_headers_oubliette_sl), [
    m_unlocked_headers_oubliette_hd_2310 EXCEPT
      !["holders"] = m_unlocked_headers_oubliette_n
  ], m_unlocked_headers_oubliette_t_2310)), m_unlocked_headers_oubliette_p_2310,
  m_unlocked_headers_oubliette_t_2310, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, Bool) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_doEndWrite(m_unlocked_headers_oubliette_st_2454, m_unlocked_headers_oubliette_p_2454,
m_unlocked_headers_oubliette_t_2454, m_unlocked_headers_oubliette_tok_2454, m_unlocked_headers_oubliette_hd_2454,
m_unlocked_headers_oubliette_success_2454) ==
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_sl ==
    m_unlocked_headers_oubliette_tok_2454["slot"]
  IN
  IF m_unlocked_headers_oubliette_tokState(m_unlocked_headers_oubliette_hd_2454,
  m_unlocked_headers_oubliette_tok_2454)
    = m_unlocked_headers_oubliette_Stale
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2454, m_unlocked_headers_oubliette_p_2454,
  m_unlocked_headers_oubliette_t_2454, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Stale))
  ELSE IF m_unlocked_headers_oubliette_hd_2454["writer"]
    /= m_unlocked_headers_oubliette_t_2454
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2454, m_unlocked_headers_oubliette_p_2454,
  m_unlocked_headers_oubliette_t_2454, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_NoHolder))
  ELSE IF m_unlocked_headers_oubliette_hd_2454["state"]
    = m_unlocked_headers_oubliette_Dead
  THEN IF m_unlocked_headers_oubliette_hd_2454["holders"] = 0
  THEN m_unlocked_headers_oubliette_toWiper(m_unlocked_headers_oubliette_st_2454,
  m_unlocked_headers_oubliette_p_2454, m_unlocked_headers_oubliette_t_2454, (m_unlocked_headers_oubliette_sl),
  [ m_unlocked_headers_oubliette_hd_2454 EXCEPT !["writer"] = -1 ])
  ELSE m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_writeHdr(m_unlocked_headers_oubliette_st_2454,
  m_unlocked_headers_oubliette_p_2454, (m_unlocked_headers_oubliette_sl), [
    m_unlocked_headers_oubliette_hd_2454 EXCEPT
      !["writer"] = -1
  ], m_unlocked_headers_oubliette_t_2454)), m_unlocked_headers_oubliette_p_2454,
  m_unlocked_headers_oubliette_t_2454, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Destroyed))
  ELSE IF m_unlocked_headers_oubliette_success_2454
  THEN LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st1 ==
    m_unlocked_headers_oubliette_flag(m_unlocked_headers_oubliette_st_2454, ((m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_st_2454,
    m_unlocked_headers_oubliette_p_2454, (m_unlocked_headers_oubliette_sl)))[
      "state"
    ]
      = m_unlocked_headers_oubliette_Filled), "filledTwice")
  IN
  m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_writeHdr((m_unlocked_headers_oubliette_st1),
  m_unlocked_headers_oubliette_p_2454, (m_unlocked_headers_oubliette_sl), [
    [
      m_unlocked_headers_oubliette_hd_2454 EXCEPT
        !["state"] = m_unlocked_headers_oubliette_Filled
    ] EXCEPT
      !["writer"] = -1
  ], m_unlocked_headers_oubliette_t_2454)), m_unlocked_headers_oubliette_p_2454,
  m_unlocked_headers_oubliette_t_2454, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Ok))
  ELSE LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st1 ==
    [
      m_unlocked_headers_oubliette_st_2454 EXCEPT
        !["mem"] =
          m_unlocked_headers_oubliette_upd(m_unlocked_headers_oubliette_st_2454[
            "mem"
          ], m_unlocked_headers_oubliette_p_2454, (m_unlocked_headers_oubliette_sl),
          0)
    ]
  IN
  m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_writeHdr((m_unlocked_headers_oubliette_st1),
  m_unlocked_headers_oubliette_p_2454, (m_unlocked_headers_oubliette_sl), [
    [
      m_unlocked_headers_oubliette_hd_2454 EXCEPT
        !["state"] = m_unlocked_headers_oubliette_Empty
    ] EXCEPT
      !["writer"] = -1
  ], m_unlocked_headers_oubliette_t_2454)), m_unlocked_headers_oubliette_p_2454,
  m_unlocked_headers_oubliette_t_2454, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_doDestroy(m_unlocked_headers_oubliette_st_2613, m_unlocked_headers_oubliette_p_2613,
m_unlocked_headers_oubliette_t_2613, m_unlocked_headers_oubliette_tok_2613, m_unlocked_headers_oubliette_hd_2613) ==
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_sl ==
    m_unlocked_headers_oubliette_tok_2613["slot"]
  IN
  LET (*
    @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
  *)
  m_unlocked_headers_oubliette_ts ==
    m_unlocked_headers_oubliette_tokState(m_unlocked_headers_oubliette_hd_2613, m_unlocked_headers_oubliette_tok_2613)
  IN
  IF m_unlocked_headers_oubliette_ts = m_unlocked_headers_oubliette_Stale
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2613, m_unlocked_headers_oubliette_p_2613,
  m_unlocked_headers_oubliette_t_2613, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Stale))
  ELSE IF m_unlocked_headers_oubliette_ts
    = m_unlocked_headers_oubliette_Destroyed
  THEN m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_st_2613, m_unlocked_headers_oubliette_p_2613,
  m_unlocked_headers_oubliette_t_2613, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Ok))
  ELSE IF m_unlocked_headers_oubliette_MUTATION
    = m_unlocked_headers_oubliette_WipeOnDestroy
  THEN LET (*
    @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
  *)
  m_unlocked_headers_oubliette_cur ==
    m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_st_2613, m_unlocked_headers_oubliette_p_2613,
    (m_unlocked_headers_oubliette_sl))
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st1 ==
    m_unlocked_headers_oubliette_flag((m_unlocked_headers_oubliette_crossed(m_unlocked_headers_oubliette_st_2613,
    (m_unlocked_headers_oubliette_cur), m_unlocked_headers_oubliette_tok_2613)),
    (m_unlocked_headers_oubliette_inUse(m_unlocked_headers_oubliette_st_2613, m_unlocked_headers_oubliette_p_2613,
    (m_unlocked_headers_oubliette_sl))), "wipedUnderHolder")
  IN
  LET (*
    @type: (() => Int);
  *)
  m_unlocked_headers_oubliette_m ==
    (m_unlocked_headers_oubliette_st1)["mem"][
      m_unlocked_headers_oubliette_p_2613
    ][
      (m_unlocked_headers_oubliette_sl)
    ]
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st2 ==
    [
      [
        (m_unlocked_headers_oubliette_st1) EXCEPT
          !["mem"] =
            m_unlocked_headers_oubliette_upd((m_unlocked_headers_oubliette_st1)[
              "mem"
            ], m_unlocked_headers_oubliette_p_2613, (m_unlocked_headers_oubliette_sl),
            0)
      ] EXCEPT
        !["erased"] =
          IF m_unlocked_headers_oubliette_m > 0
          THEN (m_unlocked_headers_oubliette_st1)["erased"]
            \union {(m_unlocked_headers_oubliette_m)}
          ELSE (m_unlocked_headers_oubliette_st1)["erased"]
    ]
  IN
  m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_writeHdr((m_unlocked_headers_oubliette_st2),
  m_unlocked_headers_oubliette_p_2613, (m_unlocked_headers_oubliette_sl), [
    (m_unlocked_headers_oubliette_FREE_HEADER) EXCEPT
      !["epoch"] = m_unlocked_headers_oubliette_hd_2613["epoch"]
  ], m_unlocked_headers_oubliette_t_2613)), m_unlocked_headers_oubliette_p_2613,
  m_unlocked_headers_oubliette_t_2613, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Ok))
  ELSE LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  m_unlocked_headers_oubliette_st1 ==
    m_unlocked_headers_oubliette_crossed(m_unlocked_headers_oubliette_st_2613, (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_st_2613,
    m_unlocked_headers_oubliette_p_2613, (m_unlocked_headers_oubliette_sl))), m_unlocked_headers_oubliette_tok_2613)
  IN
  IF m_unlocked_headers_oubliette_hd_2613["holders"] = 0
    /\ m_unlocked_headers_oubliette_hd_2613["writer"] = -1
  THEN m_unlocked_headers_oubliette_toWiper((m_unlocked_headers_oubliette_st1), m_unlocked_headers_oubliette_p_2613,
  m_unlocked_headers_oubliette_t_2613, (m_unlocked_headers_oubliette_sl), m_unlocked_headers_oubliette_hd_2613)
  ELSE m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_writeHdr((m_unlocked_headers_oubliette_st1),
  m_unlocked_headers_oubliette_p_2613, (m_unlocked_headers_oubliette_sl), [
    m_unlocked_headers_oubliette_hd_2613 EXCEPT
      !["state"] = m_unlocked_headers_oubliette_Dead
  ], m_unlocked_headers_oubliette_t_2613)), m_unlocked_headers_oubliette_p_2613,
  m_unlocked_headers_oubliette_t_2613, (m_unlocked_headers_oubliette_Idle), (m_unlocked_headers_oubliette_Ok))

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_safetyButLock ==
  m_unlocked_headers_oubliette_noWipeUnderHolder
    /\ m_unlocked_headers_oubliette_epochsUnique
    /\ m_unlocked_headers_oubliette_tokenReachesOwn
    /\ m_unlocked_headers_oubliette_noEmptyUse
    /\ m_unlocked_headers_oubliette_filledNotZero
    /\ m_unlocked_headers_oubliette_fillOnce
    /\ m_unlocked_headers_oubliette_noExportAfterDestroy
    /\ m_unlocked_headers_oubliette_confinement
    /\ m_unlocked_headers_oubliette_erasure
    /\ m_unlocked_headers_oubliette_childNoInheritedUse
    /\ m_unlocked_headers_oubliette_lockOwnerLive
    /\ m_unlocked_headers_oubliette_noReleaseUnderflow
    /\ m_unlocked_headers_oubliette_exitWipesUnheld

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
m_unlocked_headers_oubliette_commitOp(m_unlocked_headers_oubliette_st_3134, m_unlocked_headers_oubliette_p_3134,
m_unlocked_headers_oubliette_t_3134, m_unlocked_headers_oubliette_op_3134, m_unlocked_headers_oubliette_hd_3134,
m_unlocked_headers_oubliette_sl_3134) ==
  CASE VariantTag(m_unlocked_headers_oubliette_op_3134) = "OCreate"
      -> LET (*
        @type: (({ tag: Str }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA0(m_unlocked_headers_oubliette___3099) ==
        m_unlocked_headers_oubliette_doCreate(m_unlocked_headers_oubliette_st_3134,
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        m_unlocked_headers_oubliette_sl_3134)
      IN
      __QUINT_LAMBDA0((VariantGetUnsafe("OCreate", m_unlocked_headers_oubliette_op_3134)))
    [] VariantTag(m_unlocked_headers_oubliette_op_3134) = "OAcquire"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA1(m_unlocked_headers_oubliette_k_3102) ==
        m_unlocked_headers_oubliette_doAcquire(m_unlocked_headers_oubliette_st_3134,
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        m_unlocked_headers_oubliette_k_3102, m_unlocked_headers_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA1((VariantGetUnsafe("OAcquire", m_unlocked_headers_oubliette_op_3134)))
    [] VariantTag(m_unlocked_headers_oubliette_op_3134) = "OAcquireFresh"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA2(m_unlocked_headers_oubliette_k_3105) ==
        m_unlocked_headers_oubliette_doStartWrite(m_unlocked_headers_oubliette_st_3134,
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        m_unlocked_headers_oubliette_k_3105, m_unlocked_headers_oubliette_hd_3134,
        (m_unlocked_headers_oubliette_Idle))
      IN
      __QUINT_LAMBDA2((VariantGetUnsafe("OAcquireFresh", m_unlocked_headers_oubliette_op_3134)))
    [] VariantTag(m_unlocked_headers_oubliette_op_3134) = "OFillStart"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA3(m_unlocked_headers_oubliette_k_3108) ==
        m_unlocked_headers_oubliette_doStartWrite(m_unlocked_headers_oubliette_st_3134,
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        m_unlocked_headers_oubliette_k_3108, m_unlocked_headers_oubliette_hd_3134,
        (m_unlocked_headers_oubliette_Fill([tok |->
            m_unlocked_headers_oubliette_k_3108,
          written |-> FALSE])))
      IN
      __QUINT_LAMBDA3((VariantGetUnsafe("OFillStart", m_unlocked_headers_oubliette_op_3134)))
    [] VariantTag(m_unlocked_headers_oubliette_op_3134) = "ORelease"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA4(m_unlocked_headers_oubliette_k_3111) ==
        m_unlocked_headers_oubliette_doRelease(m_unlocked_headers_oubliette_st_3134,
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        m_unlocked_headers_oubliette_k_3111, m_unlocked_headers_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA4((VariantGetUnsafe("ORelease", m_unlocked_headers_oubliette_op_3134)))
    [] VariantTag(m_unlocked_headers_oubliette_op_3134) = "OWriteEnd"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA5(m_unlocked_headers_oubliette_k_3114) ==
        m_unlocked_headers_oubliette_doRelease(m_unlocked_headers_oubliette_st_3134,
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        m_unlocked_headers_oubliette_k_3114, m_unlocked_headers_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA5((VariantGetUnsafe("OWriteEnd", m_unlocked_headers_oubliette_op_3134)))
    [] VariantTag(m_unlocked_headers_oubliette_op_3134) = "OReleaseFresh"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA6(m_unlocked_headers_oubliette_k_3117) ==
        m_unlocked_headers_oubliette_doEndWrite(m_unlocked_headers_oubliette_st_3134,
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        m_unlocked_headers_oubliette_k_3117, m_unlocked_headers_oubliette_hd_3134,
        (m_unlocked_headers_oubliette_MUTATION
            = m_unlocked_headers_oubliette_PlainFreshRelease
          \/ m_unlocked_headers_oubliette_st_3134["verdict"][
            m_unlocked_headers_oubliette_p_3134
          ][
            m_unlocked_headers_oubliette_k_3117["slot"]
          ]))
      IN
      __QUINT_LAMBDA6((VariantGetUnsafe("OReleaseFresh", m_unlocked_headers_oubliette_op_3134)))
    [] VariantTag(m_unlocked_headers_oubliette_op_3134) = "OFillEnd"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA7(m_unlocked_headers_oubliette_k_3120) ==
        m_unlocked_headers_oubliette_doEndWrite(m_unlocked_headers_oubliette_st_3134,
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        m_unlocked_headers_oubliette_k_3120, m_unlocked_headers_oubliette_hd_3134,
        (m_unlocked_headers_oubliette_st_3134["mem"][
          m_unlocked_headers_oubliette_p_3134
        ][
          m_unlocked_headers_oubliette_k_3120["slot"]
        ]
          > 0))
      IN
      __QUINT_LAMBDA7((VariantGetUnsafe("OFillEnd", m_unlocked_headers_oubliette_op_3134)))
    [] VariantTag(m_unlocked_headers_oubliette_op_3134) = "ODestroy"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA8(m_unlocked_headers_oubliette_k_3123) ==
        m_unlocked_headers_oubliette_doDestroy(m_unlocked_headers_oubliette_st_3134,
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        m_unlocked_headers_oubliette_k_3123, m_unlocked_headers_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA8((VariantGetUnsafe("ODestroy", m_unlocked_headers_oubliette_op_3134)))
    [] VariantTag(m_unlocked_headers_oubliette_op_3134) = "OExport"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA9(m_unlocked_headers_oubliette_k_3126) ==
        m_unlocked_headers_oubliette_doExport(m_unlocked_headers_oubliette_st_3134,
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        m_unlocked_headers_oubliette_k_3126, m_unlocked_headers_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA9((VariantGetUnsafe("OExport", m_unlocked_headers_oubliette_op_3134)))
    [] VariantTag(m_unlocked_headers_oubliette_op_3134) = "OWriteStart"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA10(m_unlocked_headers_oubliette_k_3129) ==
        LET (*
          @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
        *)
        m_unlocked_headers_oubliette_st1 ==
          m_unlocked_headers_oubliette_doAcquire(m_unlocked_headers_oubliette_st_3134,
          m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
          m_unlocked_headers_oubliette_k_3129, m_unlocked_headers_oubliette_hd_3134)
        IN
        IF (m_unlocked_headers_oubliette_st1)["lastOk"]
        THEN m_unlocked_headers_oubliette_go((m_unlocked_headers_oubliette_st1),
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        (m_unlocked_headers_oubliette_Writing([tok |->
            m_unlocked_headers_oubliette_k_3129])), (m_unlocked_headers_oubliette_Ok))
        ELSE m_unlocked_headers_oubliette_st1
      IN
      __QUINT_LAMBDA10((VariantGetUnsafe("OWriteStart", m_unlocked_headers_oubliette_op_3134)))
    [] VariantTag(m_unlocked_headers_oubliette_op_3134) = "OFree"
      -> LET (*
        @type: ((Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA11(m_unlocked_headers_oubliette_x_3132) ==
        m_unlocked_headers_oubliette_doFree(m_unlocked_headers_oubliette_st_3134,
        m_unlocked_headers_oubliette_p_3134, m_unlocked_headers_oubliette_t_3134,
        m_unlocked_headers_oubliette_x_3132, m_unlocked_headers_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA11((VariantGetUnsafe("OFree", m_unlocked_headers_oubliette_op_3134)))

(*
  @type: (() => Bool);
*)
q_inv == m_unlocked_headers_oubliette_safetyButLock

(*
  @type: ((Int, Int, OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int })) => Bool);
*)
m_unlocked_headers_oubliette_enter(m_unlocked_headers_oubliette_p_1693, m_unlocked_headers_oubliette_t_1693,
m_unlocked_headers_oubliette_op_1693) ==
  \E m_unlocked_headers_oubliette_sl \in m_unlocked_headers_oubliette_SLOT_IDS:
    m_unlocked_headers_oubliette_t_1693
        \in m_unlocked_headers_oubliette_s["alive"][
          m_unlocked_headers_oubliette_p_1693
        ]
      /\ ~(m_unlocked_headers_oubliette_s["ended"][
        m_unlocked_headers_oubliette_p_1693
      ])
      /\ (IF ~(m_unlocked_headers_oubliette_s["armed"][
          m_unlocked_headers_oubliette_p_1693
        ])
        /\ m_unlocked_headers_oubliette_MUTATION
          /= m_unlocked_headers_oubliette_NoChildCheck
      THEN m_unlocked_headers_oubliette_s'
        := m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_1693,
        m_unlocked_headers_oubliette_t_1693, m_unlocked_headers_oubliette_s[
          "pc"
        ][
          m_unlocked_headers_oubliette_p_1693
        ][
          m_unlocked_headers_oubliette_t_1693
        ], (m_unlocked_headers_oubliette_Child))
      ELSE IF m_unlocked_headers_oubliette_ATOMIC
      THEN m_unlocked_headers_oubliette_s["lock"][
          m_unlocked_headers_oubliette_p_1693
        ]
          = -1
        /\ (m_unlocked_headers_oubliette_op_1693
            /= m_unlocked_headers_oubliette_OCreate
          \/ (m_unlocked_headers_oubliette_s["nextCreation"]
              < m_unlocked_headers_oubliette_MAX_CREATIONS
            /\ (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_1693,
            m_unlocked_headers_oubliette_sl))[
              "state"
            ]
              = m_unlocked_headers_oubliette_Free))
        /\ m_unlocked_headers_oubliette_s'
          := m_unlocked_headers_oubliette_unlockIn((m_unlocked_headers_oubliette_commitOp([
            m_unlocked_headers_oubliette_s EXCEPT
              !["lock"] =
                [
                  m_unlocked_headers_oubliette_s["lock"] EXCEPT
                    ![m_unlocked_headers_oubliette_p_1693] =
                      m_unlocked_headers_oubliette_t_1693
                ]
          ], m_unlocked_headers_oubliette_p_1693, m_unlocked_headers_oubliette_t_1693,
          m_unlocked_headers_oubliette_op_1693, (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s,
          m_unlocked_headers_oubliette_p_1693, (m_unlocked_headers_oubliette_opSlot(m_unlocked_headers_oubliette_op_1693)))),
          m_unlocked_headers_oubliette_sl)), m_unlocked_headers_oubliette_p_1693)
      ELSE IF m_unlocked_headers_oubliette_MUTATION
        = m_unlocked_headers_oubliette_UnlockedHeaders
      THEN m_unlocked_headers_oubliette_s'
        := m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_1693,
        m_unlocked_headers_oubliette_t_1693, (m_unlocked_headers_oubliette_InCore([op |->
            m_unlocked_headers_oubliette_op_1693,
          snap |->
            m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_1693,
            (m_unlocked_headers_oubliette_opSlot(m_unlocked_headers_oubliette_op_1693)))])),
        (m_unlocked_headers_oubliette_Ok))
      ELSE m_unlocked_headers_oubliette_s["lock"][
          m_unlocked_headers_oubliette_p_1693
        ]
          = -1
        /\ m_unlocked_headers_oubliette_s'
          := [
            (m_unlocked_headers_oubliette_go(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_1693,
            m_unlocked_headers_oubliette_t_1693, (m_unlocked_headers_oubliette_InCore([op |->
                m_unlocked_headers_oubliette_op_1693,
              snap |->
                m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_1693,
                (m_unlocked_headers_oubliette_opSlot(m_unlocked_headers_oubliette_op_1693)))])),
            (m_unlocked_headers_oubliette_Ok))) EXCEPT
              !["lock"] =
                [
                  m_unlocked_headers_oubliette_s["lock"] EXCEPT
                    ![m_unlocked_headers_oubliette_p_1693] =
                      m_unlocked_headers_oubliette_t_1693
                ]
          ])

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_commit(m_unlocked_headers_oubliette_p_3249, m_unlocked_headers_oubliette_t_3249) ==
  \E m_unlocked_headers_oubliette_sl \in m_unlocked_headers_oubliette_SLOT_IDS:
    LET (*
      @type: (() => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
    *)
    m_unlocked_headers_oubliette_x ==
      m_unlocked_headers_oubliette_s["pc"][m_unlocked_headers_oubliette_p_3249][
        m_unlocked_headers_oubliette_t_3249
      ]
    IN
    LET (*
      @type: (() => { op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } });
    *)
    m_unlocked_headers_oubliette_c ==
      m_unlocked_headers_oubliette_coreOf((m_unlocked_headers_oubliette_x))
    IN
    LET (*
      @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
    *)
    m_unlocked_headers_oubliette_hd ==
      IF m_unlocked_headers_oubliette_MUTATION
        = m_unlocked_headers_oubliette_UnlockedHeaders
      THEN (m_unlocked_headers_oubliette_c)["snap"]
      ELSE m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_3249,
      (m_unlocked_headers_oubliette_opSlot((m_unlocked_headers_oubliette_c)[
        "op"
      ])))
    IN
    m_unlocked_headers_oubliette_t_3249
        \in m_unlocked_headers_oubliette_s["alive"][
          m_unlocked_headers_oubliette_p_3249
        ]
      /\ ~(m_unlocked_headers_oubliette_s["ended"][
        m_unlocked_headers_oubliette_p_3249
      ])
      /\ m_unlocked_headers_oubliette_isInCore((m_unlocked_headers_oubliette_x))
      /\ (m_unlocked_headers_oubliette_MUTATION
          = m_unlocked_headers_oubliette_UnlockedHeaders
        \/ m_unlocked_headers_oubliette_s["lock"][
          m_unlocked_headers_oubliette_p_3249
        ]
          = m_unlocked_headers_oubliette_t_3249)
      /\ ((m_unlocked_headers_oubliette_c)["op"]
          /= m_unlocked_headers_oubliette_OCreate
        \/ (m_unlocked_headers_oubliette_s["nextCreation"]
            < m_unlocked_headers_oubliette_MAX_CREATIONS
          /\ (m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_3249,
          m_unlocked_headers_oubliette_sl))[
            "state"
          ]
            = m_unlocked_headers_oubliette_Free))
      /\ (LET (*
        @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      m_unlocked_headers_oubliette_st1 ==
        m_unlocked_headers_oubliette_commitOp(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_3249,
        m_unlocked_headers_oubliette_t_3249, (m_unlocked_headers_oubliette_c)[
          "op"
        ], (m_unlocked_headers_oubliette_hd), m_unlocked_headers_oubliette_sl)
      IN
      m_unlocked_headers_oubliette_s'
        := m_unlocked_headers_oubliette_unlock((m_unlocked_headers_oubliette_flag((m_unlocked_headers_oubliette_st1),
        (~(m_unlocked_headers_oubliette_s["armed"][
            m_unlocked_headers_oubliette_p_3249
          ])
          /\ (m_unlocked_headers_oubliette_st1)["lastOk"]), "childInherited")), m_unlocked_headers_oubliette_p_3249))

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_startOp(m_unlocked_headers_oubliette_p_1773, m_unlocked_headers_oubliette_t_1773) ==
  \E m_unlocked_headers_oubliette_tok \in m_unlocked_headers_oubliette_s[
    "tokens"
  ][
    m_unlocked_headers_oubliette_p_1773
  ]:
    \E m_unlocked_headers_oubliette_kind \in 0 .. 7:
      m_unlocked_headers_oubliette_s["pc"][m_unlocked_headers_oubliette_p_1773][
          m_unlocked_headers_oubliette_t_1773
        ]
          = m_unlocked_headers_oubliette_Idle
        /\ (LET (*
          @type: (() => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
        *)
        m_unlocked_headers_oubliette_op ==
          IF m_unlocked_headers_oubliette_kind = 0
          THEN m_unlocked_headers_oubliette_OCreate
          ELSE IF m_unlocked_headers_oubliette_kind = 1
          THEN m_unlocked_headers_oubliette_OAcquire(m_unlocked_headers_oubliette_tok)
          ELSE IF m_unlocked_headers_oubliette_kind = 2
          THEN m_unlocked_headers_oubliette_OAcquireFresh(m_unlocked_headers_oubliette_tok)
          ELSE IF m_unlocked_headers_oubliette_kind = 3
          THEN m_unlocked_headers_oubliette_ORelease(m_unlocked_headers_oubliette_tok)
          ELSE IF m_unlocked_headers_oubliette_kind = 4
          THEN m_unlocked_headers_oubliette_ODestroy(m_unlocked_headers_oubliette_tok)
          ELSE IF m_unlocked_headers_oubliette_kind = 5
          THEN m_unlocked_headers_oubliette_OFillStart(m_unlocked_headers_oubliette_tok)
          ELSE IF m_unlocked_headers_oubliette_kind = 6
          THEN m_unlocked_headers_oubliette_OExport(m_unlocked_headers_oubliette_tok)
          ELSE m_unlocked_headers_oubliette_OWriteStart(m_unlocked_headers_oubliette_tok)
        IN
        m_unlocked_headers_oubliette_enter(m_unlocked_headers_oubliette_p_1773, m_unlocked_headers_oubliette_t_1773,
        (m_unlocked_headers_oubliette_op)))

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_freeAfterWipe(m_unlocked_headers_oubliette_p_3414, m_unlocked_headers_oubliette_t_3414) ==
  LET (*
    @type: (() => { creation: Int, slot: Int });
  *)
  m_unlocked_headers_oubliette_w ==
    m_unlocked_headers_oubliette_wipeOf(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_3414
    ][
      m_unlocked_headers_oubliette_t_3414
    ])
  IN
  m_unlocked_headers_oubliette_isWipe(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_3414
    ][
      m_unlocked_headers_oubliette_t_3414
    ])
    /\ (m_unlocked_headers_oubliette_w)["creation"] = -2
    /\ m_unlocked_headers_oubliette_enter(m_unlocked_headers_oubliette_p_3414, m_unlocked_headers_oubliette_t_3414,
    (m_unlocked_headers_oubliette_OFree((m_unlocked_headers_oubliette_w)["slot"])))

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_fillEnd(m_unlocked_headers_oubliette_p_3579, m_unlocked_headers_oubliette_t_3579) ==
  LET (*
    @type: (() => { tok: { creation: Int, epoch: Int, slot: Int }, written: Bool });
  *)
  m_unlocked_headers_oubliette_f ==
    m_unlocked_headers_oubliette_fillOf(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_3579
    ][
      m_unlocked_headers_oubliette_t_3579
    ])
  IN
  m_unlocked_headers_oubliette_isFill(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_3579
    ][
      m_unlocked_headers_oubliette_t_3579
    ])
    /\ (m_unlocked_headers_oubliette_f)["written"]
    /\ m_unlocked_headers_oubliette_enter(m_unlocked_headers_oubliette_p_3579, m_unlocked_headers_oubliette_t_3579,
    (m_unlocked_headers_oubliette_OFillEnd((m_unlocked_headers_oubliette_f)[
      "tok"
    ])))

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_releaseFresh(m_unlocked_headers_oubliette_p_3885, m_unlocked_headers_oubliette_t_3885) ==
  \E m_unlocked_headers_oubliette_sl \in m_unlocked_headers_oubliette_SLOT_IDS:
    LET (*
      @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
    *)
    m_unlocked_headers_oubliette_hd ==
      m_unlocked_headers_oubliette_h(m_unlocked_headers_oubliette_s, m_unlocked_headers_oubliette_p_3885,
      m_unlocked_headers_oubliette_sl)
    IN
    m_unlocked_headers_oubliette_s["pc"][m_unlocked_headers_oubliette_p_3885][
        m_unlocked_headers_oubliette_t_3885
      ]
        = m_unlocked_headers_oubliette_Idle
      /\ (m_unlocked_headers_oubliette_hd)["writer"]
        = m_unlocked_headers_oubliette_t_3885
      /\ (m_unlocked_headers_oubliette_hd)["state"]
        = m_unlocked_headers_oubliette_Filling
      /\ m_unlocked_headers_oubliette_enter(m_unlocked_headers_oubliette_p_3885,
      m_unlocked_headers_oubliette_t_3885, (m_unlocked_headers_oubliette_OReleaseFresh([slot |->
          m_unlocked_headers_oubliette_sl,
        epoch |-> (m_unlocked_headers_oubliette_hd)["epoch"],
        creation |-> (m_unlocked_headers_oubliette_hd)["creation"]])))

(*
  @type: ((Int, Int) => Bool);
*)
m_unlocked_headers_oubliette_writeEnd(m_unlocked_headers_oubliette_p_3993, m_unlocked_headers_oubliette_t_3993) ==
  m_unlocked_headers_oubliette_isWriting(m_unlocked_headers_oubliette_s["pc"][
      m_unlocked_headers_oubliette_p_3993
    ][
      m_unlocked_headers_oubliette_t_3993
    ])
    /\ m_unlocked_headers_oubliette_enter(m_unlocked_headers_oubliette_p_3993, m_unlocked_headers_oubliette_t_3993,
    (m_unlocked_headers_oubliette_OWriteEnd((m_unlocked_headers_oubliette_writingOf(m_unlocked_headers_oubliette_s[
      "pc"
    ][
      m_unlocked_headers_oubliette_p_3993
    ][
      m_unlocked_headers_oubliette_t_3993
    ])))))

(*
  @type: (() => Bool);
*)
m_unlocked_headers_oubliette_step ==
  \E m_unlocked_headers_oubliette_p \in m_unlocked_headers_oubliette_ACTIVE:
    \E m_unlocked_headers_oubliette_t \in m_unlocked_headers_oubliette_THREAD_IDS:
      m_unlocked_headers_oubliette_startOp(m_unlocked_headers_oubliette_p, m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_commit(m_unlocked_headers_oubliette_p, m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_wipe(m_unlocked_headers_oubliette_p, m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_freeAfterWipe(m_unlocked_headers_oubliette_p,
        m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_fillWrite(m_unlocked_headers_oubliette_p,
        m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_fillEnd(m_unlocked_headers_oubliette_p, m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_consumerStart(m_unlocked_headers_oubliette_p,
        m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_consumerFinish(m_unlocked_headers_oubliette_p,
        m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_releaseFresh(m_unlocked_headers_oubliette_p,
        m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_writeChunk(m_unlocked_headers_oubliette_p,
        m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_writeEnd(m_unlocked_headers_oubliette_p,
        m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_fork(m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_rearm(m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_exitStart(m_unlocked_headers_oubliette_p,
        m_unlocked_headers_oubliette_t)
        \/ m_unlocked_headers_oubliette_exitStep(m_unlocked_headers_oubliette_p,
        m_unlocked_headers_oubliette_t)

(*
  @type: (() => Bool);
*)
q_step == m_unlocked_headers_oubliette_step

================================================================================
