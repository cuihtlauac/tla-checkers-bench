--------------------------- MODULE design_secretmem ---------------------------

EXTENDS Integers, Sequences, FiniteSets, TLC, Apalache, Variants

(*
  @type: (() => Fallback({ tag: Str }) | Secretmem({ tag: Str }));
*)
Secretmem == Variant("Secretmem", [tag |-> "UNIT"])

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
NoMutation == Variant("NoMutation", [tag |-> "UNIT"])

VARIABLE
  (*
    @type: { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) };
  *)
  design_secretmem_oubliette_s

(*
  @type: (() => Set(Int));
*)
design_secretmem_oubliette_PROCS == { 0, 1 }

(*
  @type: (() => Int);
*)
design_secretmem_oubliette_NUM_SLOTS == 2

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
design_secretmem_oubliette_Free == Variant("Free", [tag |-> "UNIT"])

(*
  @type: (() => Int);
*)
design_secretmem_oubliette_NUM_THREADS == 2

(*
  @type: (() => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
design_secretmem_oubliette_Idle == Variant("Idle", [tag |-> "UNIT"])

(*
  @type: (() => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
design_secretmem_oubliette_Done == Variant("Done", [tag |-> "UNIT"])

(*
  @type: (() => { creation: Int, epoch: Int, slot: Int });
*)
design_secretmem_oubliette_NO_TOKEN ==
  [slot |-> 0, epoch |-> 0, creation |-> -1]

(*
  @type: (() => Bool);
*)
design_secretmem_oubliette_FORKS == TRUE

(*
  @type: (() => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_OCreate == Variant("OCreate", [tag |-> "UNIT"])

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_OAcquire(design_secretmem_oubliette___OAcquireParam_527) ==
  Variant("OAcquire", design_secretmem_oubliette___OAcquireParam_527)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_OAcquireFresh(design_secretmem_oubliette___OAcquireFreshParam_533) ==
  Variant("OAcquireFresh", design_secretmem_oubliette___OAcquireFreshParam_533)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_ORelease(design_secretmem_oubliette___OReleaseParam_539) ==
  Variant("ORelease", design_secretmem_oubliette___OReleaseParam_539)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_ODestroy(design_secretmem_oubliette___ODestroyParam_551) ==
  Variant("ODestroy", design_secretmem_oubliette___ODestroyParam_551)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_OFillStart(design_secretmem_oubliette___OFillStartParam_557) ==
  Variant("OFillStart", design_secretmem_oubliette___OFillStartParam_557)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_OExport(design_secretmem_oubliette___OExportParam_569) ==
  Variant("OExport", design_secretmem_oubliette___OExportParam_569)

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_OWriteStart(design_secretmem_oubliette___OWriteStartParam_575) ==
  Variant("OWriteStart", design_secretmem_oubliette___OWriteStartParam_575)

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
design_secretmem_oubliette_NoChildCheck ==
  Variant("NoChildCheck", [tag |-> "UNIT"])

(*
  @type: (((Int -> (Int -> a)), Int, Int, a) => (Int -> (Int -> a)));
*)
design_secretmem_oubliette_upd(design_secretmem_oubliette_m_891, design_secretmem_oubliette_p_891,
design_secretmem_oubliette_k_891, design_secretmem_oubliette_v_891) ==
  [
    design_secretmem_oubliette_m_891 EXCEPT
      ![design_secretmem_oubliette_p_891] =
        [
          design_secretmem_oubliette_m_891[design_secretmem_oubliette_p_891] EXCEPT
            ![design_secretmem_oubliette_k_891] =
              design_secretmem_oubliette_v_891
        ]
  ]

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
design_secretmem_oubliette_Ok == Variant("Ok", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
design_secretmem_oubliette_Child == Variant("Child", [tag |-> "UNIT"])

(*
  @type: (() => Bool);
*)
design_secretmem_oubliette_EXITS == TRUE

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
design_secretmem_oubliette_UnlockedHeaders ==
  Variant("UnlockedHeaders", [tag |-> "UNIT"])

(*
  @type: (() => Int);
*)
design_secretmem_oubliette_MAX_CREATIONS == 3

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int) => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
*)
design_secretmem_oubliette_h(design_secretmem_oubliette_st_907, design_secretmem_oubliette_p_907,
design_secretmem_oubliette_sl_907) ==
  design_secretmem_oubliette_st_907["hdr"][design_secretmem_oubliette_p_907][
    design_secretmem_oubliette_sl_907
  ]

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
design_secretmem_oubliette_EpochReuse == Variant("EpochReuse", [tag |-> "UNIT"])

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
design_secretmem_oubliette_Empty == Variant("Empty", [tag |-> "UNIT"])

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Bool, Str) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_flag(design_secretmem_oubliette_st_938, design_secretmem_oubliette_cond_938,
design_secretmem_oubliette_name_938) ==
  IF design_secretmem_oubliette_cond_938
  THEN [
    design_secretmem_oubliette_st_938 EXCEPT
      !["bad"] =
        design_secretmem_oubliette_st_938["bad"]
          \union {design_secretmem_oubliette_name_938}
  ]
  ELSE design_secretmem_oubliette_st_938

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
design_secretmem_oubliette_Wiping == Variant("Wiping", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
design_secretmem_oubliette_Stale == Variant("Stale", [tag |-> "UNIT"])

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
design_secretmem_oubliette_Dead == Variant("Dead", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
design_secretmem_oubliette_Destroyed == Variant("Destroyed", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
design_secretmem_oubliette_Closing == Variant("Closing", [tag |-> "UNIT"])

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
design_secretmem_oubliette_Filled == Variant("Filled", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
design_secretmem_oubliette_IsEmpty == Variant("IsEmpty", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
design_secretmem_oubliette_Busy == Variant("Busy", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
design_secretmem_oubliette_AlreadyFilled ==
  Variant("AlreadyFilled", [tag |-> "UNIT"])

(*
  @type: (() => Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }));
*)
design_secretmem_oubliette_Filling == Variant("Filling", [tag |-> "UNIT"])

(*
  @type: (({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
design_secretmem_oubliette_Fill(design_secretmem_oubliette___FillParam_629) ==
  Variant("Fill", design_secretmem_oubliette___FillParam_629)

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
design_secretmem_oubliette_DoubleRelease ==
  Variant("DoubleRelease", [tag |-> "UNIT"])

(*
  @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
design_secretmem_oubliette_NoHolder == Variant("NoHolder", [tag |-> "UNIT"])

(*
  @type: (({ creation: Int, slot: Int }) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
design_secretmem_oubliette_Wipe(design_secretmem_oubliette___WipeParam_623) ==
  Variant("Wipe", design_secretmem_oubliette___WipeParam_623)

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
design_secretmem_oubliette_PlainFreshRelease ==
  Variant("PlainFreshRelease", [tag |-> "UNIT"])

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
design_secretmem_oubliette_WipeOnDestroy ==
  Variant("WipeOnDestroy", [tag |-> "UNIT"])

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
design_secretmem_oubliette_ExportAfterDestroy ==
  Variant("ExportAfterDestroy", [tag |-> "UNIT"])

(*
  @type: (({ tok: { creation: Int, epoch: Int, slot: Int } }) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
design_secretmem_oubliette_Writing(design_secretmem_oubliette___WritingParam_641) ==
  Variant("Writing", design_secretmem_oubliette___WritingParam_641)

(*
  @type: ((OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int })) => Int);
*)
design_secretmem_oubliette_opSlot(design_secretmem_oubliette_op_1534) ==
  CASE VariantTag(design_secretmem_oubliette_op_1534) = "OCreate"
      -> LET (*
        @type: (({ tag: Str }) => Int);
      *)
      __QUINT_LAMBDA12(design_secretmem_oubliette___1499) == 0
      IN
      __QUINT_LAMBDA12((VariantGetUnsafe("OCreate", design_secretmem_oubliette_op_1534)))
    [] VariantTag(design_secretmem_oubliette_op_1534) = "OAcquire"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA13(design_secretmem_oubliette_k_1502) ==
        design_secretmem_oubliette_k_1502["slot"]
      IN
      __QUINT_LAMBDA13((VariantGetUnsafe("OAcquire", design_secretmem_oubliette_op_1534)))
    [] VariantTag(design_secretmem_oubliette_op_1534) = "OAcquireFresh"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA14(design_secretmem_oubliette_k_1505) ==
        design_secretmem_oubliette_k_1505["slot"]
      IN
      __QUINT_LAMBDA14((VariantGetUnsafe("OAcquireFresh", design_secretmem_oubliette_op_1534)))
    [] VariantTag(design_secretmem_oubliette_op_1534) = "ORelease"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA15(design_secretmem_oubliette_k_1508) ==
        design_secretmem_oubliette_k_1508["slot"]
      IN
      __QUINT_LAMBDA15((VariantGetUnsafe("ORelease", design_secretmem_oubliette_op_1534)))
    [] VariantTag(design_secretmem_oubliette_op_1534) = "OReleaseFresh"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA16(design_secretmem_oubliette_k_1511) ==
        design_secretmem_oubliette_k_1511["slot"]
      IN
      __QUINT_LAMBDA16((VariantGetUnsafe("OReleaseFresh", design_secretmem_oubliette_op_1534)))
    [] VariantTag(design_secretmem_oubliette_op_1534) = "ODestroy"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA17(design_secretmem_oubliette_k_1514) ==
        design_secretmem_oubliette_k_1514["slot"]
      IN
      __QUINT_LAMBDA17((VariantGetUnsafe("ODestroy", design_secretmem_oubliette_op_1534)))
    [] VariantTag(design_secretmem_oubliette_op_1534) = "OFillStart"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA18(design_secretmem_oubliette_k_1517) ==
        design_secretmem_oubliette_k_1517["slot"]
      IN
      __QUINT_LAMBDA18((VariantGetUnsafe("OFillStart", design_secretmem_oubliette_op_1534)))
    [] VariantTag(design_secretmem_oubliette_op_1534) = "OFillEnd"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA19(design_secretmem_oubliette_k_1520) ==
        design_secretmem_oubliette_k_1520["slot"]
      IN
      __QUINT_LAMBDA19((VariantGetUnsafe("OFillEnd", design_secretmem_oubliette_op_1534)))
    [] VariantTag(design_secretmem_oubliette_op_1534) = "OExport"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA20(design_secretmem_oubliette_k_1523) ==
        design_secretmem_oubliette_k_1523["slot"]
      IN
      __QUINT_LAMBDA20((VariantGetUnsafe("OExport", design_secretmem_oubliette_op_1534)))
    [] VariantTag(design_secretmem_oubliette_op_1534) = "OWriteStart"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA21(design_secretmem_oubliette_k_1526) ==
        design_secretmem_oubliette_k_1526["slot"]
      IN
      __QUINT_LAMBDA21((VariantGetUnsafe("OWriteStart", design_secretmem_oubliette_op_1534)))
    [] VariantTag(design_secretmem_oubliette_op_1534) = "OWriteEnd"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => Int);
      *)
      __QUINT_LAMBDA22(design_secretmem_oubliette_k_1529) ==
        design_secretmem_oubliette_k_1529["slot"]
      IN
      __QUINT_LAMBDA22((VariantGetUnsafe("OWriteEnd", design_secretmem_oubliette_op_1534)))
    [] VariantTag(design_secretmem_oubliette_op_1534) = "OFree"
      -> LET (*
        @type: ((Int) => Int);
      *)
      __QUINT_LAMBDA23(design_secretmem_oubliette_sl_1532) ==
        design_secretmem_oubliette_sl_1532
      IN
      __QUINT_LAMBDA23((VariantGetUnsafe("OFree", design_secretmem_oubliette_op_1534)))

(*
  @type: (({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
design_secretmem_oubliette_InCore(design_secretmem_oubliette___InCoreParam_617) ==
  Variant("InCore", design_secretmem_oubliette___InCoreParam_617)

(*
  @type: ((Int) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_OFree(design_secretmem_oubliette___OFreeParam_587) ==
  Variant("OFree", design_secretmem_oubliette___OFreeParam_587)

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
design_secretmem_oubliette_isInCore(design_secretmem_oubliette_x_2766) ==
  CASE VariantTag(design_secretmem_oubliette_x_2766) = "InCore"
      -> LET (*
        @type: (({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) => Bool);
      *)
      __QUINT_LAMBDA26(design_secretmem_oubliette___2761) == TRUE
      IN
      __QUINT_LAMBDA26((VariantGetUnsafe("InCore", design_secretmem_oubliette_x_2766)))
    [] OTHER
      -> (LET (*
        @type: ((d) => Bool);
      *)
      __QUINT_LAMBDA27(design_secretmem_oubliette___2764) == FALSE
      IN
      __QUINT_LAMBDA27({}))

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { creation: Int, slot: Int });
*)
design_secretmem_oubliette_wipeOf(design_secretmem_oubliette_x_2825) ==
  CASE VariantTag(design_secretmem_oubliette_x_2825) = "Wipe"
      -> LET (*
        @type: (({ creation: Int, slot: Int }) => { creation: Int, slot: Int });
      *)
      __QUINT_LAMBDA28(design_secretmem_oubliette_w_2820) ==
        design_secretmem_oubliette_w_2820
      IN
      __QUINT_LAMBDA28((VariantGetUnsafe("Wipe", design_secretmem_oubliette_x_2825)))
    [] OTHER
      -> (LET (*
        @type: ((e) => { creation: Int, slot: Int });
      *)
      __QUINT_LAMBDA29(design_secretmem_oubliette___2823) ==
        [slot |-> 0, creation |-> -3]
      IN
      __QUINT_LAMBDA29({}))

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
design_secretmem_oubliette_isWipe(design_secretmem_oubliette_x_2803) ==
  CASE VariantTag(design_secretmem_oubliette_x_2803) = "Wipe"
      -> LET (*
        @type: (({ creation: Int, slot: Int }) => Bool);
      *)
      __QUINT_LAMBDA30(design_secretmem_oubliette___2798) == TRUE
      IN
      __QUINT_LAMBDA30((VariantGetUnsafe("Wipe", design_secretmem_oubliette_x_2803)))
    [] OTHER
      -> (LET (*
        @type: ((f) => Bool);
      *)
      __QUINT_LAMBDA31(design_secretmem_oubliette___2801) == FALSE
      IN
      __QUINT_LAMBDA31({}))

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
design_secretmem_oubliette_BytesGenerator ==
  Variant("BytesGenerator", [tag |-> "UNIT"])

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
design_secretmem_oubliette_isFill(design_secretmem_oubliette_x_2840) ==
  CASE VariantTag(design_secretmem_oubliette_x_2840) = "Fill"
      -> LET (*
        @type: (({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) => Bool);
      *)
      __QUINT_LAMBDA34(design_secretmem_oubliette___2835) == TRUE
      IN
      __QUINT_LAMBDA34((VariantGetUnsafe("Fill", design_secretmem_oubliette_x_2840)))
    [] OTHER
      -> (LET (*
        @type: ((h) => Bool);
      *)
      __QUINT_LAMBDA35(design_secretmem_oubliette___2838) == FALSE
      IN
      __QUINT_LAMBDA35({}))

(*
  @type: (() => Int);
*)
design_secretmem_oubliette_MAX_SECRETS == 3

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_OFillEnd(design_secretmem_oubliette___OFillEndParam_563) ==
  Variant("OFillEnd", design_secretmem_oubliette___OFillEndParam_563)

(*
  @type: (() => Bool);
*)
design_secretmem_oubliette_USE_CHECK == FALSE

(*
  @type: (({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
design_secretmem_oubliette_Compute(design_secretmem_oubliette___ComputeParam_635) ==
  Variant("Compute", design_secretmem_oubliette___ComputeParam_635)

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
design_secretmem_oubliette_isCompute(design_secretmem_oubliette_x_2876) ==
  CASE VariantTag(design_secretmem_oubliette_x_2876) = "Compute"
      -> LET (*
        @type: (({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) => Bool);
      *)
      __QUINT_LAMBDA38(design_secretmem_oubliette___2871) == TRUE
      IN
      __QUINT_LAMBDA38((VariantGetUnsafe("Compute", design_secretmem_oubliette_x_2876)))
    [] OTHER
      -> (LET (*
        @type: ((j) => Bool);
      *)
      __QUINT_LAMBDA39(design_secretmem_oubliette___2874) == FALSE
      IN
      __QUINT_LAMBDA39({}))

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_OReleaseFresh(design_secretmem_oubliette___OReleaseFreshParam_545) ==
  Variant("OReleaseFresh", design_secretmem_oubliette___OReleaseFreshParam_545)

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
design_secretmem_oubliette_isWriting(design_secretmem_oubliette_x_2915) ==
  CASE VariantTag(design_secretmem_oubliette_x_2915) = "Writing"
      -> LET (*
        @type: (({ tok: { creation: Int, epoch: Int, slot: Int } }) => Bool);
      *)
      __QUINT_LAMBDA42(design_secretmem_oubliette___2910) == TRUE
      IN
      __QUINT_LAMBDA42((VariantGetUnsafe("Writing", design_secretmem_oubliette_x_2915)))
    [] OTHER
      -> (LET (*
        @type: ((l) => Bool);
      *)
      __QUINT_LAMBDA43(design_secretmem_oubliette___2913) == FALSE
      IN
      __QUINT_LAMBDA43({}))

(*
  @type: (({ creation: Int, epoch: Int, slot: Int }) => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
*)
design_secretmem_oubliette_OWriteEnd(design_secretmem_oubliette___OWriteEndParam_581) ==
  Variant("OWriteEnd", design_secretmem_oubliette___OWriteEndParam_581)

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
design_secretmem_oubliette_NoAtfork == Variant("NoAtfork", [tag |-> "UNIT"])

(*
  @type: (() => Fallback({ tag: Str }) | Secretmem({ tag: Str }));
*)
design_secretmem_oubliette_Secretmem == Variant("Secretmem", [tag |-> "UNIT"])

(*
  @type: ((Int) => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
*)
design_secretmem_oubliette_Exiting(design_secretmem_oubliette___ExitingParam_647) ==
  Variant("Exiting", design_secretmem_oubliette___ExitingParam_647)

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Int);
*)
design_secretmem_oubliette_exitingOf(design_secretmem_oubliette_x_2963) ==
  CASE VariantTag(design_secretmem_oubliette_x_2963) = "Exiting"
      -> LET (*
        @type: ((Int) => Int);
      *)
      __QUINT_LAMBDA49(design_secretmem_oubliette_k_2958) ==
        design_secretmem_oubliette_k_2958
      IN
      __QUINT_LAMBDA49((VariantGetUnsafe("Exiting", design_secretmem_oubliette_x_2963)))
    [] OTHER
      -> (LET (*
        @type: ((o) => Int);
      *)
      __QUINT_LAMBDA50(design_secretmem_oubliette___2961) == -1
      IN
      __QUINT_LAMBDA50({}))

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => Bool);
*)
design_secretmem_oubliette_isExiting(design_secretmem_oubliette_x_2947) ==
  CASE VariantTag(design_secretmem_oubliette_x_2947) = "Exiting"
      -> LET (*
        @type: ((Int) => Bool);
      *)
      __QUINT_LAMBDA51(design_secretmem_oubliette___2942) == TRUE
      IN
      __QUINT_LAMBDA51((VariantGetUnsafe("Exiting", design_secretmem_oubliette_x_2947)))
    [] OTHER
      -> (LET (*
        @type: ((p) => Bool);
      *)
      __QUINT_LAMBDA52(design_secretmem_oubliette___2945) == FALSE
      IN
      __QUINT_LAMBDA52({}))

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
design_secretmem_oubliette_BlockingExitLock ==
  Variant("BlockingExitLock", [tag |-> "UNIT"])

(*
  @type: (() => Int);
*)
design_secretmem_oubliette_MAX_TRYLOCK == 2

(*
  @type: (() => Set(Int));
*)
design_secretmem_oubliette_SLOT_IDS ==
  0 .. design_secretmem_oubliette_NUM_SLOTS - 1

(*
  @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
*)
design_secretmem_oubliette_FREE_HEADER ==
  [state |-> design_secretmem_oubliette_Free,
    holders |-> 0,
    writer |-> -1,
    epoch |-> 0,
    creation |-> -1]

(*
  @type: (() => Set(Int));
*)
design_secretmem_oubliette_THREAD_IDS ==
  0 .. design_secretmem_oubliette_NUM_THREADS - 1

(*
  @type: (() => Set(Int));
*)
design_secretmem_oubliette_ACTIVE ==
  IF design_secretmem_oubliette_FORKS THEN { 0, 1 } ELSE {0}

(*
  @type: (() => BlockingExitLock({ tag: Str }) | BytesGenerator({ tag: Str }) | DoubleRelease({ tag: Str }) | EpochReuse({ tag: Str }) | ExportAfterDestroy({ tag: Str }) | NoAtfork({ tag: Str }) | NoChildCheck({ tag: Str }) | NoMutation({ tag: Str }) | PlainFreshRelease({ tag: Str }) | UnlockedHeaders({ tag: Str }) | WipeOnDestroy({ tag: Str }));
*)
design_secretmem_oubliette_MUTATION == NoMutation

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }), AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str })) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_go(design_secretmem_oubliette_st_1027, design_secretmem_oubliette_p_1027,
design_secretmem_oubliette_t_1027, design_secretmem_oubliette_nextPc_1027, design_secretmem_oubliette_out_1027) ==
  [
    [
      design_secretmem_oubliette_st_1027 EXCEPT
        !["pc"] =
          design_secretmem_oubliette_upd(design_secretmem_oubliette_st_1027[
            "pc"
          ], design_secretmem_oubliette_p_1027, design_secretmem_oubliette_t_1027,
          design_secretmem_oubliette_nextPc_1027)
    ] EXCEPT
      !["lastOk"] =
        design_secretmem_oubliette_out_1027 = design_secretmem_oubliette_Ok
  ]

(*
  @type: (({ creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, { creation: Int, epoch: Int, slot: Int }) => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
*)
design_secretmem_oubliette_tokState(design_secretmem_oubliette_hd_974, design_secretmem_oubliette_tok_974) ==
  IF (design_secretmem_oubliette_hd_974["epoch"]
        /= design_secretmem_oubliette_tok_974["epoch"]
      \/ design_secretmem_oubliette_hd_974["state"]
        = design_secretmem_oubliette_Free)
    \/ design_secretmem_oubliette_hd_974["state"]
      = design_secretmem_oubliette_Wiping
  THEN design_secretmem_oubliette_Stale
  ELSE IF design_secretmem_oubliette_hd_974["state"]
    = design_secretmem_oubliette_Dead
  THEN design_secretmem_oubliette_Destroyed
  ELSE design_secretmem_oubliette_Ok

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, { creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_crossed(design_secretmem_oubliette_st_999, design_secretmem_oubliette_hd_999,
design_secretmem_oubliette_tok_999) ==
  design_secretmem_oubliette_flag(design_secretmem_oubliette_st_999, (design_secretmem_oubliette_tok_999[
      "creation"
    ]
      >= 0
    /\ design_secretmem_oubliette_tok_999["creation"]
      /= design_secretmem_oubliette_hd_999["creation"]), "crossedToken")

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { tok: { creation: Int, epoch: Int, slot: Int }, written: Bool });
*)
design_secretmem_oubliette_fillOf(design_secretmem_oubliette_x_2861) ==
  CASE VariantTag(design_secretmem_oubliette_x_2861) = "Fill"
      -> LET (*
        @type: (({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) => { tok: { creation: Int, epoch: Int, slot: Int }, written: Bool });
      *)
      __QUINT_LAMBDA32(design_secretmem_oubliette_f_2856) ==
        design_secretmem_oubliette_f_2856
      IN
      __QUINT_LAMBDA32((VariantGetUnsafe("Fill", design_secretmem_oubliette_x_2861)))
    [] OTHER
      -> (LET (*
        @type: ((g) => { tok: { creation: Int, epoch: Int, slot: Int }, written: Bool });
      *)
      __QUINT_LAMBDA33(design_secretmem_oubliette___2859) ==
        [tok |-> design_secretmem_oubliette_NO_TOKEN, written |-> FALSE]
      IN
      __QUINT_LAMBDA33({}))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }) => Bool);
*)
design_secretmem_oubliette_canDraw(design_secretmem_oubliette_st_917) ==
  design_secretmem_oubliette_st_917["nextSecret"]
    <= design_secretmem_oubliette_MAX_SECRETS

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } });
*)
design_secretmem_oubliette_computeOf(design_secretmem_oubliette_x_2900) ==
  CASE VariantTag(design_secretmem_oubliette_x_2900) = "Compute"
      -> LET (*
        @type: (({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) => { frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } });
      *)
      __QUINT_LAMBDA36(design_secretmem_oubliette_c_2895) ==
        design_secretmem_oubliette_c_2895
      IN
      __QUINT_LAMBDA36((VariantGetUnsafe("Compute", design_secretmem_oubliette_x_2900)))
    [] OTHER
      -> (LET (*
        @type: ((i) => { frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } });
      *)
      __QUINT_LAMBDA37(design_secretmem_oubliette___2898) ==
        [input |-> design_secretmem_oubliette_NO_TOKEN,
          output |-> design_secretmem_oubliette_NO_TOKEN,
          frame |-> 0]
      IN
      __QUINT_LAMBDA37({}))

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { creation: Int, epoch: Int, slot: Int });
*)
design_secretmem_oubliette_writingOf(design_secretmem_oubliette_x_2932) ==
  CASE VariantTag(design_secretmem_oubliette_x_2932) = "Writing"
      -> LET (*
        @type: (({ tok: { creation: Int, epoch: Int, slot: Int } }) => { creation: Int, epoch: Int, slot: Int });
      *)
      __QUINT_LAMBDA40(design_secretmem_oubliette_w_2927) ==
        design_secretmem_oubliette_w_2927["tok"]
      IN
      __QUINT_LAMBDA40((VariantGetUnsafe("Writing", design_secretmem_oubliette_x_2932)))
    [] OTHER
      -> (LET (*
        @type: ((k) => { creation: Int, epoch: Int, slot: Int });
      *)
      __QUINT_LAMBDA41(design_secretmem_oubliette___2930) ==
        design_secretmem_oubliette_NO_TOKEN
      IN
      __QUINT_LAMBDA41({}))

(*
  @type: (() => Fallback({ tag: Str }) | Secretmem({ tag: Str }));
*)
design_secretmem_oubliette_BACKING == Secretmem

(*
  @type: (() => Bool);
*)
design_secretmem_oubliette_childNoInheritedUse ==
  ~("childInherited" \in design_secretmem_oubliette_s["bad"])

(*
  @type: (() => Bool);
*)
design_secretmem_oubliette_init ==
  design_secretmem_oubliette_s
    = [hdr |->
        [
          design_secretmem_oubliette_p_1330 \in design_secretmem_oubliette_PROCS |->
            [
              design_secretmem_oubliette_sl_1328 \in
                design_secretmem_oubliette_SLOT_IDS |->
                design_secretmem_oubliette_FREE_HEADER
            ]
        ],
      mem |->
        [
          design_secretmem_oubliette_p_1340 \in design_secretmem_oubliette_PROCS |->
            [
              design_secretmem_oubliette_sl_1338 \in
                design_secretmem_oubliette_SLOT_IDS |->
                0
            ]
        ],
      pc |->
        [
          design_secretmem_oubliette_p_1355 \in design_secretmem_oubliette_PROCS |->
            [
              design_secretmem_oubliette_t_1353 \in
                design_secretmem_oubliette_THREAD_IDS |->
                IF design_secretmem_oubliette_p_1355 = 0
                THEN design_secretmem_oubliette_Idle
                ELSE design_secretmem_oubliette_Done
            ]
        ],
      holds |->
        [
          design_secretmem_oubliette_p_1365 \in design_secretmem_oubliette_PROCS |->
            [
              design_secretmem_oubliette_t_1363 \in
                design_secretmem_oubliette_THREAD_IDS |->
                {}
            ]
        ],
      lock |->
        [
          design_secretmem_oubliette_p_1372 \in design_secretmem_oubliette_PROCS |->
            -1
        ],
      epochs |->
        [
          design_secretmem_oubliette_p_1378 \in design_secretmem_oubliette_PROCS |->
            1
        ],
      tokens |->
        [
          design_secretmem_oubliette_p_1385 \in design_secretmem_oubliette_PROCS |->
            {(design_secretmem_oubliette_NO_TOKEN)}
        ],
      alive |->
        [
          design_secretmem_oubliette_p_1396 \in design_secretmem_oubliette_PROCS |->
            IF design_secretmem_oubliette_p_1396 = 0
            THEN design_secretmem_oubliette_THREAD_IDS
            ELSE {}
        ],
      armed |->
        [
          design_secretmem_oubliette_p_1404 \in design_secretmem_oubliette_PROCS |->
            design_secretmem_oubliette_p_1404 = 0
        ],
      closing |->
        [
          design_secretmem_oubliette_p_1410 \in design_secretmem_oubliette_PROCS |->
            FALSE
        ],
      ended |->
        [
          design_secretmem_oubliette_p_1416 \in design_secretmem_oubliette_PROCS |->
            FALSE
        ],
      verdict |->
        [
          design_secretmem_oubliette_p_1426 \in design_secretmem_oubliette_PROCS |->
            [
              design_secretmem_oubliette_sl_1424 \in
                design_secretmem_oubliette_SLOT_IDS |->
                FALSE
            ]
        ],
      trylocks |->
        [
          design_secretmem_oubliette_p_1432 \in design_secretmem_oubliette_PROCS |->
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
design_secretmem_oubliette_ATOMIC ==
  (~design_secretmem_oubliette_FORKS /\ ~design_secretmem_oubliette_EXITS)
    /\ design_secretmem_oubliette_MUTATION
      /= design_secretmem_oubliette_UnlockedHeaders

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_unlock(design_secretmem_oubliette_st_1077, design_secretmem_oubliette_p_1077) ==
  IF design_secretmem_oubliette_MUTATION
    = design_secretmem_oubliette_UnlockedHeaders
  THEN design_secretmem_oubliette_st_1077
  ELSE [
    design_secretmem_oubliette_st_1077 EXCEPT
      !["lock"] =
        [
          design_secretmem_oubliette_st_1077["lock"] EXCEPT
            ![design_secretmem_oubliette_p_1077] = -1
        ]
  ]

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_writeHdr(design_secretmem_oubliette_st_1055, design_secretmem_oubliette_p_1055,
design_secretmem_oubliette_sl_1055, design_secretmem_oubliette_nh_1055, design_secretmem_oubliette_t_1055) ==
  design_secretmem_oubliette_flag([
    design_secretmem_oubliette_st_1055 EXCEPT
      !["hdr"] =
        design_secretmem_oubliette_upd(design_secretmem_oubliette_st_1055["hdr"],
        design_secretmem_oubliette_p_1055, design_secretmem_oubliette_sl_1055, design_secretmem_oubliette_nh_1055)
  ], (design_secretmem_oubliette_MUTATION
    = design_secretmem_oubliette_UnlockedHeaders), "unlockedUpdate")

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int) => Bool);
*)
design_secretmem_oubliette_inUse(design_secretmem_oubliette_st_1109, design_secretmem_oubliette_p_1109,
design_secretmem_oubliette_sl_1109) ==
  (\E design_secretmem_oubliette_u_1097 \in design_secretmem_oubliette_THREAD_IDS:
      design_secretmem_oubliette_sl_1109
        \in design_secretmem_oubliette_st_1109["holds"][
          design_secretmem_oubliette_p_1109
        ][
          design_secretmem_oubliette_u_1097
        ])
    \/ (design_secretmem_oubliette_h(design_secretmem_oubliette_st_1109, design_secretmem_oubliette_p_1109,
    design_secretmem_oubliette_sl_1109))[
      "writer"
    ]
      /= -1

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_doExport(design_secretmem_oubliette_st_2717, design_secretmem_oubliette_p_2717,
design_secretmem_oubliette_t_2717, design_secretmem_oubliette_tok_2717, design_secretmem_oubliette_hd_2717) ==
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_sl == design_secretmem_oubliette_tok_2717["slot"]
  IN
  LET (*
    @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
  *)
  design_secretmem_oubliette_ts ==
    design_secretmem_oubliette_tokState(design_secretmem_oubliette_hd_2717, design_secretmem_oubliette_tok_2717)
  IN
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_m ==
    design_secretmem_oubliette_st_2717["mem"][design_secretmem_oubliette_p_2717][
      (design_secretmem_oubliette_sl)
    ]
  IN
  IF design_secretmem_oubliette_ts = design_secretmem_oubliette_Ok
    /\ design_secretmem_oubliette_hd_2717["state"]
      = design_secretmem_oubliette_Filled
  THEN design_secretmem_oubliette_go((design_secretmem_oubliette_crossed([
    design_secretmem_oubliette_st_2717 EXCEPT
      !["exports"] =
        design_secretmem_oubliette_st_2717["exports"]
          \union {(design_secretmem_oubliette_m)}
  ], (design_secretmem_oubliette_h(design_secretmem_oubliette_st_2717, design_secretmem_oubliette_p_2717,
  (design_secretmem_oubliette_sl))), design_secretmem_oubliette_tok_2717)), design_secretmem_oubliette_p_2717,
  design_secretmem_oubliette_t_2717, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Ok))
  ELSE IF (design_secretmem_oubliette_ts = design_secretmem_oubliette_Destroyed
      /\ design_secretmem_oubliette_MUTATION
        = design_secretmem_oubliette_ExportAfterDestroy)
    /\ design_secretmem_oubliette_hd_2717["holders"] > 0
  THEN design_secretmem_oubliette_go((design_secretmem_oubliette_flag([
    design_secretmem_oubliette_st_2717 EXCEPT
      !["exports"] =
        design_secretmem_oubliette_st_2717["exports"]
          \union {(design_secretmem_oubliette_m)}
  ], TRUE, "exportDead")), design_secretmem_oubliette_p_2717, design_secretmem_oubliette_t_2717,
  (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Ok))
  ELSE design_secretmem_oubliette_go(design_secretmem_oubliette_st_2717, design_secretmem_oubliette_p_2717,
  design_secretmem_oubliette_t_2717, (design_secretmem_oubliette_Idle), (IF design_secretmem_oubliette_ts
    = design_secretmem_oubliette_Ok
  THEN design_secretmem_oubliette_IsEmpty
  ELSE design_secretmem_oubliette_ts))

(*
  @type: ((Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } });
*)
design_secretmem_oubliette_coreOf(design_secretmem_oubliette_x_2788) ==
  CASE VariantTag(design_secretmem_oubliette_x_2788) = "InCore"
      -> LET (*
        @type: (({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) => { op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } });
      *)
      __QUINT_LAMBDA24(design_secretmem_oubliette_c_2783) ==
        design_secretmem_oubliette_c_2783
      IN
      __QUINT_LAMBDA24((VariantGetUnsafe("InCore", design_secretmem_oubliette_x_2788)))
    [] OTHER
      -> (LET (*
        @type: ((c) => { op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } });
      *)
      __QUINT_LAMBDA25(design_secretmem_oubliette___2786) ==
        [op |-> design_secretmem_oubliette_OFree(0),
          snap |-> design_secretmem_oubliette_FREE_HEADER]
      IN
      __QUINT_LAMBDA25({}))

(*
  @type: ((Int, Int, Bool) => Bool);
*)
design_secretmem_oubliette_fillWriteWith(design_secretmem_oubliette_p_3526, design_secretmem_oubliette_t_3526,
design_secretmem_oubliette_success_3526) ==
  LET (*
    @type: (() => { tok: { creation: Int, epoch: Int, slot: Int }, written: Bool });
  *)
  design_secretmem_oubliette_f ==
    design_secretmem_oubliette_fillOf(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3526
    ][
      design_secretmem_oubliette_t_3526
    ])
  IN
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_sec == design_secretmem_oubliette_s["nextSecret"]
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st1 ==
    IF design_secretmem_oubliette_success_3526
    THEN [
      [
        design_secretmem_oubliette_s EXCEPT
          !["mem"] =
            design_secretmem_oubliette_upd(design_secretmem_oubliette_s["mem"], design_secretmem_oubliette_p_3526,
            (design_secretmem_oubliette_f)["tok"]["slot"], (design_secretmem_oubliette_sec))
      ] EXCEPT
        !["nextSecret"] = design_secretmem_oubliette_sec + 1
    ]
    ELSE design_secretmem_oubliette_s
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st2 ==
    IF design_secretmem_oubliette_success_3526
      /\ design_secretmem_oubliette_MUTATION
        = design_secretmem_oubliette_BytesGenerator
    THEN [
      (design_secretmem_oubliette_st1) EXCEPT
        !["heap"] =
          (design_secretmem_oubliette_st1)["heap"]
            \union {(design_secretmem_oubliette_sec)}
    ]
    ELSE design_secretmem_oubliette_st1
  IN
  design_secretmem_oubliette_t_3526
      \in design_secretmem_oubliette_s["alive"][
        design_secretmem_oubliette_p_3526
      ]
    /\ ~(design_secretmem_oubliette_s["ended"][
      design_secretmem_oubliette_p_3526
    ])
    /\ design_secretmem_oubliette_isFill(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3526
    ][
      design_secretmem_oubliette_t_3526
    ])
    /\ ~((design_secretmem_oubliette_f)["written"])
    /\ (~design_secretmem_oubliette_success_3526
      \/ design_secretmem_oubliette_canDraw(design_secretmem_oubliette_s))
    /\ design_secretmem_oubliette_s'
      := design_secretmem_oubliette_go((design_secretmem_oubliette_st2), design_secretmem_oubliette_p_3526,
      design_secretmem_oubliette_t_3526, (design_secretmem_oubliette_Fill([tok |->
          (design_secretmem_oubliette_f)["tok"],
        written |-> TRUE])), (design_secretmem_oubliette_Ok))

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_consumerStart(design_secretmem_oubliette_p_3707, design_secretmem_oubliette_t_3707) ==
  \E design_secretmem_oubliette_i \in design_secretmem_oubliette_SLOT_IDS:
    \E design_secretmem_oubliette_o \in design_secretmem_oubliette_SLOT_IDS:
      LET (*
        @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
      *)
      design_secretmem_oubliette_hi ==
        design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_3707,
        design_secretmem_oubliette_i)
      IN
      LET (*
        @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
      *)
      design_secretmem_oubliette_ho ==
        design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_3707,
        design_secretmem_oubliette_o)
      IN
      design_secretmem_oubliette_t_3707
          \in design_secretmem_oubliette_s["alive"][
            design_secretmem_oubliette_p_3707
          ]
        /\ ~(design_secretmem_oubliette_s["ended"][
          design_secretmem_oubliette_p_3707
        ])
        /\ design_secretmem_oubliette_s["pc"][design_secretmem_oubliette_p_3707][
          design_secretmem_oubliette_t_3707
        ]
          = design_secretmem_oubliette_Idle
        /\ (design_secretmem_oubliette_USE_CHECK
          => design_secretmem_oubliette_s["armed"][
            design_secretmem_oubliette_p_3707
          ])
        /\ design_secretmem_oubliette_i
          \in design_secretmem_oubliette_s["holds"][
            design_secretmem_oubliette_p_3707
          ][
            design_secretmem_oubliette_t_3707
          ]
        /\ (design_secretmem_oubliette_ho)["writer"]
          = design_secretmem_oubliette_t_3707
        /\ (design_secretmem_oubliette_ho)["state"]
          = design_secretmem_oubliette_Filling
        /\ design_secretmem_oubliette_i /= design_secretmem_oubliette_o
        /\ design_secretmem_oubliette_s'
          := design_secretmem_oubliette_go((design_secretmem_oubliette_flag(design_secretmem_oubliette_s,
          (~(design_secretmem_oubliette_s["armed"][
            design_secretmem_oubliette_p_3707
          ])), "childInherited")), design_secretmem_oubliette_p_3707, design_secretmem_oubliette_t_3707,
          (design_secretmem_oubliette_Compute([input |->
              [slot |-> design_secretmem_oubliette_i,
                epoch |-> (design_secretmem_oubliette_hi)["epoch"],
                creation |-> (design_secretmem_oubliette_hi)["creation"]],
            output |->
              [slot |-> design_secretmem_oubliette_o,
                epoch |-> (design_secretmem_oubliette_ho)["epoch"],
                creation |-> (design_secretmem_oubliette_ho)["creation"]],
            frame |->
              design_secretmem_oubliette_s["mem"][
                design_secretmem_oubliette_p_3707
              ][
                design_secretmem_oubliette_i
              ]])), (design_secretmem_oubliette_Ok))

(*
  @type: ((Int, Int, Bool) => Bool);
*)
design_secretmem_oubliette_consumerFinishWith(design_secretmem_oubliette_p_3816,
design_secretmem_oubliette_t_3816, design_secretmem_oubliette_success_3816) ==
  LET (*
    @type: (() => { frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } });
  *)
  design_secretmem_oubliette_c ==
    design_secretmem_oubliette_computeOf(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3816
    ][
      design_secretmem_oubliette_t_3816
    ])
  IN
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_sec == design_secretmem_oubliette_s["nextSecret"]
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st1 ==
    IF design_secretmem_oubliette_success_3816
    THEN [
      [
        design_secretmem_oubliette_s EXCEPT
          !["mem"] =
            design_secretmem_oubliette_upd(design_secretmem_oubliette_s["mem"], design_secretmem_oubliette_p_3816,
            (design_secretmem_oubliette_c)["output"]["slot"], (design_secretmem_oubliette_sec))
      ] EXCEPT
        !["nextSecret"] = design_secretmem_oubliette_sec + 1
    ]
    ELSE [
      design_secretmem_oubliette_s EXCEPT
        !["mem"] =
          design_secretmem_oubliette_upd(design_secretmem_oubliette_s["mem"], design_secretmem_oubliette_p_3816,
          (design_secretmem_oubliette_c)["output"]["slot"], 0)
    ]
  IN
  design_secretmem_oubliette_t_3816
      \in design_secretmem_oubliette_s["alive"][
        design_secretmem_oubliette_p_3816
      ]
    /\ ~(design_secretmem_oubliette_s["ended"][
      design_secretmem_oubliette_p_3816
    ])
    /\ design_secretmem_oubliette_isCompute(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3816
    ][
      design_secretmem_oubliette_t_3816
    ])
    /\ (~design_secretmem_oubliette_success_3816
      \/ design_secretmem_oubliette_canDraw(design_secretmem_oubliette_s))
    /\ design_secretmem_oubliette_s'
      := design_secretmem_oubliette_go([
        (design_secretmem_oubliette_st1) EXCEPT
          !["verdict"] =
            design_secretmem_oubliette_upd((design_secretmem_oubliette_st1)[
              "verdict"
            ], design_secretmem_oubliette_p_3816, (design_secretmem_oubliette_c)[
              "output"
            ][
              "slot"
            ], design_secretmem_oubliette_success_3816)
      ], design_secretmem_oubliette_p_3816, design_secretmem_oubliette_t_3816, (design_secretmem_oubliette_Idle),
      (design_secretmem_oubliette_Ok))

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_writeChunk(design_secretmem_oubliette_p_3965, design_secretmem_oubliette_t_3965) ==
  LET (*
    @type: (() => { creation: Int, epoch: Int, slot: Int });
  *)
  design_secretmem_oubliette_k ==
    design_secretmem_oubliette_writingOf(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3965
    ][
      design_secretmem_oubliette_t_3965
    ])
  IN
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_m ==
    design_secretmem_oubliette_s["mem"][design_secretmem_oubliette_p_3965][
      (design_secretmem_oubliette_k)["slot"]
    ]
  IN
  design_secretmem_oubliette_t_3965
      \in design_secretmem_oubliette_s["alive"][
        design_secretmem_oubliette_p_3965
      ]
    /\ ~(design_secretmem_oubliette_s["ended"][
      design_secretmem_oubliette_p_3965
    ])
    /\ design_secretmem_oubliette_isWriting(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3965
    ][
      design_secretmem_oubliette_t_3965
    ])
    /\ (design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_3965,
    (design_secretmem_oubliette_k)["slot"]))[
      "state"
    ]
      /= design_secretmem_oubliette_Dead
    /\ design_secretmem_oubliette_m > 0
    /\ ~(design_secretmem_oubliette_m \in design_secretmem_oubliette_s["sent"])
    /\ design_secretmem_oubliette_s'
      := [
        design_secretmem_oubliette_s EXCEPT
          !["sent"] =
            design_secretmem_oubliette_s["sent"]
              \union {(design_secretmem_oubliette_m)}
      ]

(*
  @type: ((Int) => Bool);
*)
design_secretmem_oubliette_fork(design_secretmem_oubliette_t_4195) ==
  design_secretmem_oubliette_FORKS
    /\ design_secretmem_oubliette_t_4195
      \in design_secretmem_oubliette_s["alive"][0]
    /\ ~(design_secretmem_oubliette_s["ended"][0])
    /\ design_secretmem_oubliette_s["pc"][0][design_secretmem_oubliette_t_4195]
      = design_secretmem_oubliette_Idle
    /\ design_secretmem_oubliette_s["alive"][1] = {}
    /\ ~(design_secretmem_oubliette_s["ended"][1])
    /\ ((design_secretmem_oubliette_MUTATION
          = design_secretmem_oubliette_NoAtfork
        \/ design_secretmem_oubliette_MUTATION
          = design_secretmem_oubliette_UnlockedHeaders)
      \/ design_secretmem_oubliette_s["lock"][0] = -1)
    /\ design_secretmem_oubliette_s'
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
                          design_secretmem_oubliette_s EXCEPT
                            !["hdr"] =
                              [
                                design_secretmem_oubliette_s["hdr"] EXCEPT
                                  ![1] = design_secretmem_oubliette_s["hdr"][0]
                              ]
                        ] EXCEPT
                          !["mem"] =
                            [
                              design_secretmem_oubliette_s["mem"] EXCEPT
                                ![1] =
                                  [
                                    design_secretmem_oubliette_sl_4075 \in
                                      design_secretmem_oubliette_SLOT_IDS |->
                                      IF design_secretmem_oubliette_BACKING
                                        = design_secretmem_oubliette_Secretmem
                                      THEN -1
                                      ELSE 0
                                  ]
                            ]
                      ] EXCEPT
                        !["pc"] =
                          [
                            design_secretmem_oubliette_s["pc"] EXCEPT
                              ![1] =
                                [
                                  design_secretmem_oubliette_u_4091 \in
                                    design_secretmem_oubliette_THREAD_IDS |->
                                    IF design_secretmem_oubliette_u_4091
                                      = design_secretmem_oubliette_t_4195
                                    THEN design_secretmem_oubliette_Idle
                                    ELSE design_secretmem_oubliette_Done
                                ]
                          ]
                    ] EXCEPT
                      !["holds"] =
                        [
                          design_secretmem_oubliette_s["holds"] EXCEPT
                            ![1] =
                              [
                                design_secretmem_oubliette_u_4113 \in
                                  design_secretmem_oubliette_THREAD_IDS |->
                                  IF design_secretmem_oubliette_u_4113
                                    = design_secretmem_oubliette_t_4195
                                  THEN design_secretmem_oubliette_s["holds"][0][
                                    design_secretmem_oubliette_t_4195
                                  ]
                                  ELSE {}
                              ]
                        ]
                  ] EXCEPT
                    !["lock"] =
                      [
                        design_secretmem_oubliette_s["lock"] EXCEPT
                          ![1] =
                            IF design_secretmem_oubliette_MUTATION
                              = design_secretmem_oubliette_NoAtfork
                            THEN design_secretmem_oubliette_s["lock"][0]
                            ELSE -1
                      ]
                ] EXCEPT
                  !["epochs"] =
                    [
                      design_secretmem_oubliette_s["epochs"] EXCEPT
                        ![1] = design_secretmem_oubliette_s["epochs"][0]
                    ]
              ] EXCEPT
                !["tokens"] =
                  [
                    design_secretmem_oubliette_s["tokens"] EXCEPT
                      ![1] = design_secretmem_oubliette_s["tokens"][0]
                  ]
            ] EXCEPT
              !["alive"] =
                [
                  design_secretmem_oubliette_s["alive"] EXCEPT
                    ![1] = {design_secretmem_oubliette_t_4195}
                ]
          ] EXCEPT
            !["armed"] =
              [ design_secretmem_oubliette_s["armed"] EXCEPT ![1] = FALSE ]
        ] EXCEPT
          !["verdict"] =
            [
              design_secretmem_oubliette_s["verdict"] EXCEPT
                ![1] = design_secretmem_oubliette_s["verdict"][0]
            ]
      ]

(*
  @type: ((Int) => Bool);
*)
design_secretmem_oubliette_rearm(design_secretmem_oubliette_t_4305) ==
  design_secretmem_oubliette_t_4305 \in design_secretmem_oubliette_s["alive"][1]
    /\ ~(design_secretmem_oubliette_s["ended"][1])
    /\ ~(design_secretmem_oubliette_s["armed"][1])
    /\ design_secretmem_oubliette_s["pc"][1][design_secretmem_oubliette_t_4305]
      = design_secretmem_oubliette_Idle
    /\ ((design_secretmem_oubliette_MUTATION
          = design_secretmem_oubliette_NoAtfork
        \/ design_secretmem_oubliette_MUTATION
          = design_secretmem_oubliette_UnlockedHeaders)
      \/ design_secretmem_oubliette_s["lock"][1] = -1)
    /\ design_secretmem_oubliette_s'
      := [
        [
          [
            [
              design_secretmem_oubliette_s EXCEPT
                !["hdr"] =
                  [
                    design_secretmem_oubliette_s["hdr"] EXCEPT
                      ![1] =
                        [
                          design_secretmem_oubliette_sl_4265 \in
                            design_secretmem_oubliette_SLOT_IDS |->
                            [
                              [
                                [
                                  (design_secretmem_oubliette_h(design_secretmem_oubliette_s,
                                  1, design_secretmem_oubliette_sl_4265)) EXCEPT
                                    !["state"] = design_secretmem_oubliette_Free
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
                  design_secretmem_oubliette_s["mem"] EXCEPT
                    ![1] =
                      [
                        design_secretmem_oubliette_sl_4276 \in
                          design_secretmem_oubliette_SLOT_IDS |->
                          0
                      ]
                ]
          ] EXCEPT
            !["holds"] =
              [
                design_secretmem_oubliette_s["holds"] EXCEPT
                  ![1] =
                    [
                      design_secretmem_oubliette_u_4287 \in
                        design_secretmem_oubliette_THREAD_IDS |->
                        {}
                    ]
              ]
        ] EXCEPT
          !["armed"] =
            [ design_secretmem_oubliette_s["armed"] EXCEPT ![1] = TRUE ]
      ]

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_exitStart(design_secretmem_oubliette_p_4376, design_secretmem_oubliette_t_4376) ==
  design_secretmem_oubliette_EXITS
    /\ design_secretmem_oubliette_t_4376
      \in design_secretmem_oubliette_s["alive"][
        design_secretmem_oubliette_p_4376
      ]
    /\ ~(design_secretmem_oubliette_s["ended"][
      design_secretmem_oubliette_p_4376
    ])
    /\ (\A design_secretmem_oubliette_u_4344 \in design_secretmem_oubliette_THREAD_IDS:
      CASE VariantTag(design_secretmem_oubliette_s["pc"][
          design_secretmem_oubliette_p_4376
        ][
          design_secretmem_oubliette_u_4344
        ])
          = "Exiting"
          -> LET (*
            @type: ((Int) => Bool);
          *)
          __QUINT_LAMBDA44(design_secretmem_oubliette___4339) == FALSE
          IN
          __QUINT_LAMBDA44((VariantGetUnsafe("Exiting", design_secretmem_oubliette_s[
            "pc"
          ][
            design_secretmem_oubliette_p_4376
          ][
            design_secretmem_oubliette_u_4344
          ])))
        [] OTHER
          -> (LET (*
            @type: ((n) => Bool);
          *)
          __QUINT_LAMBDA45(design_secretmem_oubliette___4342) == TRUE
          IN
          __QUINT_LAMBDA45({})))
    /\ (CASE VariantTag(design_secretmem_oubliette_s["pc"][
        design_secretmem_oubliette_p_4376
      ][
        design_secretmem_oubliette_t_4376
      ])
        = "Idle"
        -> LET (*
          @type: (({ tag: Str }) => Bool);
        *)
        __QUINT_LAMBDA46(design_secretmem_oubliette___4358) == TRUE
        IN
        __QUINT_LAMBDA46((VariantGetUnsafe("Idle", design_secretmem_oubliette_s[
          "pc"
        ][
          design_secretmem_oubliette_p_4376
        ][
          design_secretmem_oubliette_t_4376
        ])))
      [] VariantTag(design_secretmem_oubliette_s["pc"][
        design_secretmem_oubliette_p_4376
      ][
        design_secretmem_oubliette_t_4376
      ])
        = "InCore"
        -> LET (*
          @type: (({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) => Bool);
        *)
        __QUINT_LAMBDA47(design_secretmem_oubliette___4361) == TRUE
        IN
        __QUINT_LAMBDA47((VariantGetUnsafe("InCore", design_secretmem_oubliette_s[
          "pc"
        ][
          design_secretmem_oubliette_p_4376
        ][
          design_secretmem_oubliette_t_4376
        ])))
      [] OTHER
        -> (LET (*
          @type: ((m) => Bool);
        *)
        __QUINT_LAMBDA48(design_secretmem_oubliette___4364) == FALSE
        IN
        __QUINT_LAMBDA48({})))
    /\ design_secretmem_oubliette_s'
      := design_secretmem_oubliette_go(design_secretmem_oubliette_s, design_secretmem_oubliette_p_4376,
      design_secretmem_oubliette_t_4376, (design_secretmem_oubliette_Exiting(0)),
      (design_secretmem_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_endProcess(design_secretmem_oubliette_st_1321, design_secretmem_oubliette_p_1321) ==
  LET (*
    @type: (() => Set(Int));
  *)
  design_secretmem_oubliette_left ==
    {
      design_secretmem_oubliette_x_1212 \in
        {
          (design_secretmem_oubliette_st_1321["mem"][
            design_secretmem_oubliette_p_1321
          ][
            design_secretmem_oubliette_sl_1206
          ]):
            design_secretmem_oubliette_sl_1206 \in
              design_secretmem_oubliette_SLOT_IDS
        }:
        design_secretmem_oubliette_x_1212 > 0
    }
  IN
  LET (*
    @type: (() => Set(Int));
  *)
  design_secretmem_oubliette_frames ==
    {
      design_secretmem_oubliette_x_1251 \in
        {
          (CASE VariantTag(design_secretmem_oubliette_st_1321["pc"][
              design_secretmem_oubliette_p_1321
            ][
              design_secretmem_oubliette_t_1245
            ])
              = "Compute"
              -> LET (*
                @type: (({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) => Int);
              *)
              __QUINT_LAMBDA53(design_secretmem_oubliette_c_1240) ==
                design_secretmem_oubliette_c_1240["frame"]
              IN
              __QUINT_LAMBDA53((VariantGetUnsafe("Compute", design_secretmem_oubliette_st_1321[
                "pc"
              ][
                design_secretmem_oubliette_p_1321
              ][
                design_secretmem_oubliette_t_1245
              ])))
            [] OTHER
              -> (LET (*
                @type: ((q) => Int);
              *)
              __QUINT_LAMBDA54(design_secretmem_oubliette___1243) == 0
              IN
              __QUINT_LAMBDA54({}))):
            design_secretmem_oubliette_t_1245 \in
              {
                design_secretmem_oubliette_t_1224 \in
                  design_secretmem_oubliette_THREAD_IDS:
                  design_secretmem_oubliette_t_1224
                    \in design_secretmem_oubliette_st_1321["alive"][
                      design_secretmem_oubliette_p_1321
                    ]
              }
        }:
        design_secretmem_oubliette_x_1251 > 0
    }
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_gone ==
    [
      [
        [
          [
            design_secretmem_oubliette_st_1321 EXCEPT
              !["alive"] =
                [
                  design_secretmem_oubliette_st_1321["alive"] EXCEPT
                    ![design_secretmem_oubliette_p_1321] = {}
                ]
          ] EXCEPT
            !["ended"] =
              [
                design_secretmem_oubliette_st_1321["ended"] EXCEPT
                  ![design_secretmem_oubliette_p_1321] = TRUE
              ]
        ] EXCEPT
          !["pc"] =
            [
              design_secretmem_oubliette_st_1321["pc"] EXCEPT
                ![design_secretmem_oubliette_p_1321] =
                  [
                    design_secretmem_oubliette_t_1276 \in
                      design_secretmem_oubliette_THREAD_IDS |->
                      design_secretmem_oubliette_Done
                  ]
            ]
      ] EXCEPT
        !["mem"] =
          [
            design_secretmem_oubliette_st_1321["mem"] EXCEPT
              ![design_secretmem_oubliette_p_1321] =
                [
                  design_secretmem_oubliette_sl_1287 \in
                    design_secretmem_oubliette_SLOT_IDS |->
                    0
                ]
          ]
    ]
  IN
  IF design_secretmem_oubliette_BACKING = design_secretmem_oubliette_Secretmem
  THEN [
    (design_secretmem_oubliette_gone) EXCEPT
      !["erased"] =
        (design_secretmem_oubliette_gone)["erased"]
          \union design_secretmem_oubliette_left
  ]
  ELSE [
    (design_secretmem_oubliette_gone) EXCEPT
      !["residue"] =
        ((design_secretmem_oubliette_gone)["residue"]
          \union design_secretmem_oubliette_left)
          \union design_secretmem_oubliette_frames
  ]

(*
  @type: (() => Bool);
*)
q_inv == design_secretmem_oubliette_childNoInheritedUse

(*
  @type: (() => Bool);
*)
q_init == design_secretmem_oubliette_init

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_unlockIn(design_secretmem_oubliette_st_1119, design_secretmem_oubliette_p_1119) ==
  design_secretmem_oubliette_unlock(design_secretmem_oubliette_st_1119, design_secretmem_oubliette_p_1119)

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_doCreate(design_secretmem_oubliette_st_1871, design_secretmem_oubliette_p_1871,
design_secretmem_oubliette_t_1871, design_secretmem_oubliette_sl_1871) ==
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_e ==
    IF design_secretmem_oubliette_MUTATION
      = design_secretmem_oubliette_EpochReuse
    THEN design_secretmem_oubliette_sl_1871 + 1
    ELSE design_secretmem_oubliette_st_1871["epochs"][
      design_secretmem_oubliette_p_1871
    ]
  IN
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_c ==
    design_secretmem_oubliette_st_1871["nextCreation"]
  IN
  LET (*
    @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
  *)
  design_secretmem_oubliette_nh ==
    [state |-> design_secretmem_oubliette_Empty,
      holders |-> 0,
      writer |-> -1,
      epoch |-> design_secretmem_oubliette_e,
      creation |-> design_secretmem_oubliette_c]
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st1 ==
    design_secretmem_oubliette_writeHdr(design_secretmem_oubliette_st_1871, design_secretmem_oubliette_p_1871,
    design_secretmem_oubliette_sl_1871, (design_secretmem_oubliette_nh), design_secretmem_oubliette_t_1871)
  IN
  design_secretmem_oubliette_go([
    [
      [
        (design_secretmem_oubliette_st1) EXCEPT
          !["epochs"] =
            [
              (design_secretmem_oubliette_st1)["epochs"] EXCEPT
                ![design_secretmem_oubliette_p_1871] =
                  (design_secretmem_oubliette_st1)["epochs"][
                    design_secretmem_oubliette_p_1871
                  ]
                    + 1
            ]
      ] EXCEPT
        !["nextCreation"] = design_secretmem_oubliette_c + 1
    ] EXCEPT
      !["tokens"] =
        [
          (design_secretmem_oubliette_st1)["tokens"] EXCEPT
            ![design_secretmem_oubliette_p_1871] =
              (design_secretmem_oubliette_st1)["tokens"][
                design_secretmem_oubliette_p_1871
              ]
                \union {[slot |-> design_secretmem_oubliette_sl_1871,
                  epoch |-> design_secretmem_oubliette_e,
                  creation |-> design_secretmem_oubliette_c]}
        ]
  ], design_secretmem_oubliette_p_1871, design_secretmem_oubliette_t_1871, (design_secretmem_oubliette_Idle),
  (design_secretmem_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_doAcquire(design_secretmem_oubliette_st_2049, design_secretmem_oubliette_p_2049,
design_secretmem_oubliette_t_2049, design_secretmem_oubliette_tok_2049, design_secretmem_oubliette_hd_2049) ==
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_sl == design_secretmem_oubliette_tok_2049["slot"]
  IN
  LET (*
    @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
  *)
  design_secretmem_oubliette_ts ==
    design_secretmem_oubliette_tokState(design_secretmem_oubliette_hd_2049, design_secretmem_oubliette_tok_2049)
  IN
  IF design_secretmem_oubliette_st_2049["closing"][
    design_secretmem_oubliette_p_2049
  ]
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2049, design_secretmem_oubliette_p_2049,
  design_secretmem_oubliette_t_2049, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Closing))
  ELSE IF design_secretmem_oubliette_ts /= design_secretmem_oubliette_Ok
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2049, design_secretmem_oubliette_p_2049,
  design_secretmem_oubliette_t_2049, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_ts))
  ELSE IF design_secretmem_oubliette_hd_2049["state"]
    /= design_secretmem_oubliette_Filled
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2049, design_secretmem_oubliette_p_2049,
  design_secretmem_oubliette_t_2049, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_IsEmpty))
  ELSE IF design_secretmem_oubliette_sl
    \in design_secretmem_oubliette_st_2049["holds"][
      design_secretmem_oubliette_p_2049
    ][
      design_secretmem_oubliette_t_2049
    ]
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2049, design_secretmem_oubliette_p_2049,
  design_secretmem_oubliette_t_2049, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Busy))
  ELSE LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st1 ==
    design_secretmem_oubliette_crossed(design_secretmem_oubliette_st_2049, (design_secretmem_oubliette_h(design_secretmem_oubliette_st_2049,
    design_secretmem_oubliette_p_2049, (design_secretmem_oubliette_sl))), design_secretmem_oubliette_tok_2049)
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st2 ==
    design_secretmem_oubliette_writeHdr((design_secretmem_oubliette_st1), design_secretmem_oubliette_p_2049,
    (design_secretmem_oubliette_sl), [
      design_secretmem_oubliette_hd_2049 EXCEPT
        !["holders"] = design_secretmem_oubliette_hd_2049["holders"] + 1
    ], design_secretmem_oubliette_t_2049)
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st3 ==
    design_secretmem_oubliette_flag((design_secretmem_oubliette_st2), ((design_secretmem_oubliette_h(design_secretmem_oubliette_st_2049,
    design_secretmem_oubliette_p_2049, (design_secretmem_oubliette_sl)))[
      "state"
    ]
      /= design_secretmem_oubliette_Filled), "emptyUsed")
  IN
  design_secretmem_oubliette_go([
    (design_secretmem_oubliette_st3) EXCEPT
      !["holds"] =
        design_secretmem_oubliette_upd((design_secretmem_oubliette_st3)["holds"],
        design_secretmem_oubliette_p_2049, design_secretmem_oubliette_t_2049, ((design_secretmem_oubliette_st3)[
          "holds"
        ][
          design_secretmem_oubliette_p_2049
        ][
          design_secretmem_oubliette_t_2049
        ]
          \union {(design_secretmem_oubliette_sl)}))
  ], design_secretmem_oubliette_p_2049, design_secretmem_oubliette_t_2049, (design_secretmem_oubliette_Idle),
  (design_secretmem_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } })) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_doStartWrite(design_secretmem_oubliette_st_2165, design_secretmem_oubliette_p_2165,
design_secretmem_oubliette_t_2165, design_secretmem_oubliette_tok_2165, design_secretmem_oubliette_hd_2165,
design_secretmem_oubliette_nextPc_2165) ==
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_sl == design_secretmem_oubliette_tok_2165["slot"]
  IN
  LET (*
    @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
  *)
  design_secretmem_oubliette_ts ==
    design_secretmem_oubliette_tokState(design_secretmem_oubliette_hd_2165, design_secretmem_oubliette_tok_2165)
  IN
  IF design_secretmem_oubliette_st_2165["closing"][
    design_secretmem_oubliette_p_2165
  ]
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2165, design_secretmem_oubliette_p_2165,
  design_secretmem_oubliette_t_2165, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Closing))
  ELSE IF design_secretmem_oubliette_ts /= design_secretmem_oubliette_Ok
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2165, design_secretmem_oubliette_p_2165,
  design_secretmem_oubliette_t_2165, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_ts))
  ELSE IF design_secretmem_oubliette_hd_2165["state"]
    = design_secretmem_oubliette_Filled
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2165, design_secretmem_oubliette_p_2165,
  design_secretmem_oubliette_t_2165, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_AlreadyFilled))
  ELSE IF design_secretmem_oubliette_hd_2165["state"]
      /= design_secretmem_oubliette_Empty
    \/ design_secretmem_oubliette_hd_2165["writer"] /= -1
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2165, design_secretmem_oubliette_p_2165,
  design_secretmem_oubliette_t_2165, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Busy))
  ELSE LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st1 ==
    design_secretmem_oubliette_crossed(design_secretmem_oubliette_st_2165, (design_secretmem_oubliette_h(design_secretmem_oubliette_st_2165,
    design_secretmem_oubliette_p_2165, (design_secretmem_oubliette_sl))), design_secretmem_oubliette_tok_2165)
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st2 ==
    [
      (design_secretmem_oubliette_st1) EXCEPT
        !["verdict"] =
          design_secretmem_oubliette_upd((design_secretmem_oubliette_st1)[
            "verdict"
          ], design_secretmem_oubliette_p_2165, (design_secretmem_oubliette_sl),
          FALSE)
    ]
  IN
  design_secretmem_oubliette_go((design_secretmem_oubliette_writeHdr((design_secretmem_oubliette_st2),
  design_secretmem_oubliette_p_2165, (design_secretmem_oubliette_sl), [
    [
      design_secretmem_oubliette_hd_2165 EXCEPT
        !["state"] = design_secretmem_oubliette_Filling
    ] EXCEPT
      !["writer"] = design_secretmem_oubliette_t_2165
  ], design_secretmem_oubliette_t_2165)), design_secretmem_oubliette_p_2165, design_secretmem_oubliette_t_2165,
  design_secretmem_oubliette_nextPc_2165, (design_secretmem_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, Int, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_toWiper(design_secretmem_oubliette_st_1915, design_secretmem_oubliette_p_1915,
design_secretmem_oubliette_t_1915, design_secretmem_oubliette_sl_1915, design_secretmem_oubliette_hd_1915) ==
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st1 ==
    design_secretmem_oubliette_writeHdr(design_secretmem_oubliette_st_1915, design_secretmem_oubliette_p_1915,
    design_secretmem_oubliette_sl_1915, [
      [
        [
          design_secretmem_oubliette_hd_1915 EXCEPT
            !["state"] = design_secretmem_oubliette_Wiping
        ] EXCEPT
          !["holders"] = 0
      ] EXCEPT
        !["writer"] = -1
    ], design_secretmem_oubliette_t_1915)
  IN
  design_secretmem_oubliette_go((design_secretmem_oubliette_st1), design_secretmem_oubliette_p_1915,
  design_secretmem_oubliette_t_1915, (design_secretmem_oubliette_Wipe([slot |->
      design_secretmem_oubliette_sl_1915,
    creation |-> design_secretmem_oubliette_hd_1915["creation"]])), (design_secretmem_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, Int, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_doFree(design_secretmem_oubliette_st_2751, design_secretmem_oubliette_p_2751,
design_secretmem_oubliette_t_2751, design_secretmem_oubliette_sl_2751, design_secretmem_oubliette_hd_2751) ==
  design_secretmem_oubliette_go((design_secretmem_oubliette_writeHdr(design_secretmem_oubliette_st_2751,
  design_secretmem_oubliette_p_2751, design_secretmem_oubliette_sl_2751, [
    [
      [
        design_secretmem_oubliette_hd_2751 EXCEPT
          !["state"] = design_secretmem_oubliette_Free
      ] EXCEPT
        !["holders"] = 0
    ] EXCEPT
      !["writer"] = -1
  ], design_secretmem_oubliette_t_2751)), design_secretmem_oubliette_p_2751, design_secretmem_oubliette_t_2751,
  (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Ok))

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_wipe(design_secretmem_oubliette_p_3375, design_secretmem_oubliette_t_3375) ==
  LET (*
    @type: (() => { creation: Int, slot: Int });
  *)
  design_secretmem_oubliette_w ==
    design_secretmem_oubliette_wipeOf(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3375
    ][
      design_secretmem_oubliette_t_3375
    ])
  IN
  LET (*
    @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
  *)
  design_secretmem_oubliette_cur ==
    design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_3375,
    (design_secretmem_oubliette_w)["slot"])
  IN
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_m ==
    design_secretmem_oubliette_s["mem"][design_secretmem_oubliette_p_3375][
      (design_secretmem_oubliette_w)["slot"]
    ]
  IN
  design_secretmem_oubliette_t_3375
      \in design_secretmem_oubliette_s["alive"][
        design_secretmem_oubliette_p_3375
      ]
    /\ ~(design_secretmem_oubliette_s["ended"][
      design_secretmem_oubliette_p_3375
    ])
    /\ design_secretmem_oubliette_isWipe(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3375
    ][
      design_secretmem_oubliette_t_3375
    ])
    /\ (design_secretmem_oubliette_w)["creation"] /= -2
    /\ (LET (*
      @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
    *)
    design_secretmem_oubliette_st1 ==
      design_secretmem_oubliette_flag((design_secretmem_oubliette_flag(design_secretmem_oubliette_s,
      (design_secretmem_oubliette_inUse(design_secretmem_oubliette_s, design_secretmem_oubliette_p_3375,
      (design_secretmem_oubliette_w)["slot"])), "wipedUnderHolder")), ((design_secretmem_oubliette_cur)[
        "creation"
      ]
        /= (design_secretmem_oubliette_w)["creation"]), "crossedToken")
    IN
    design_secretmem_oubliette_s'
      := design_secretmem_oubliette_go([
        [
          (design_secretmem_oubliette_st1) EXCEPT
            !["mem"] =
              design_secretmem_oubliette_upd((design_secretmem_oubliette_st1)[
                "mem"
              ], design_secretmem_oubliette_p_3375, (design_secretmem_oubliette_w)[
                "slot"
              ], 0)
        ] EXCEPT
          !["erased"] =
            IF design_secretmem_oubliette_m > 0
            THEN (design_secretmem_oubliette_st1)["erased"]
              \union {(design_secretmem_oubliette_m)}
            ELSE (design_secretmem_oubliette_st1)["erased"]
      ], design_secretmem_oubliette_p_3375, design_secretmem_oubliette_t_3375, (design_secretmem_oubliette_Wipe([slot |->
          (design_secretmem_oubliette_w)["slot"],
        creation |-> -2])), (design_secretmem_oubliette_Ok)))

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_fillWrite(design_secretmem_oubliette_p_3543, design_secretmem_oubliette_t_3543) ==
  \E design_secretmem_oubliette_success \in { TRUE, FALSE }:
    design_secretmem_oubliette_fillWriteWith(design_secretmem_oubliette_p_3543, design_secretmem_oubliette_t_3543,
    design_secretmem_oubliette_success)

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_consumerFinish(design_secretmem_oubliette_p_3833, design_secretmem_oubliette_t_3833) ==
  \E design_secretmem_oubliette_success \in { TRUE, FALSE }:
    design_secretmem_oubliette_consumerFinishWith(design_secretmem_oubliette_p_3833,
    design_secretmem_oubliette_t_3833, design_secretmem_oubliette_success)

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_exitStep(design_secretmem_oubliette_p_4640, design_secretmem_oubliette_t_4640) ==
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_k ==
    design_secretmem_oubliette_exitingOf(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_4640
    ][
      design_secretmem_oubliette_t_4640
    ])
  IN
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_owner ==
    design_secretmem_oubliette_s["lock"][design_secretmem_oubliette_p_4640]
  IN
  LET (*
    @type: (() => Set(Int));
  *)
  design_secretmem_oubliette_unheld ==
    {
      design_secretmem_oubliette_sl_4418 \in design_secretmem_oubliette_SLOT_IDS:
        (design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_4640,
          design_secretmem_oubliette_sl_4418))[
            "holders"
          ]
            = 0
          /\ (design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_4640,
          design_secretmem_oubliette_sl_4418))[
            "writer"
          ]
            = -1
    }
  IN
  LET (*
    @type: (() => Set(Int));
  *)
  design_secretmem_oubliette_held ==
    design_secretmem_oubliette_SLOT_IDS \ design_secretmem_oubliette_unheld
  IN
  LET (*
    @type: (() => Set(Int));
  *)
  design_secretmem_oubliette_wipedSecrets ==
    {
      design_secretmem_oubliette_x_4440 \in
        {
          (design_secretmem_oubliette_s["mem"][
            design_secretmem_oubliette_p_4640
          ][
            design_secretmem_oubliette_sl_4434
          ]):
            design_secretmem_oubliette_sl_4434 \in
              design_secretmem_oubliette_unheld
        }:
        design_secretmem_oubliette_x_4440 > 0
    }
  IN
  LET (*
    @type: (() => Set(Int));
  *)
  design_secretmem_oubliette_heldSecrets ==
    {
      design_secretmem_oubliette_x_4458 \in
        {
          (design_secretmem_oubliette_s["mem"][
            design_secretmem_oubliette_p_4640
          ][
            design_secretmem_oubliette_sl_4452
          ]):
            design_secretmem_oubliette_sl_4452 \in
              design_secretmem_oubliette_held
        }:
        design_secretmem_oubliette_x_4458 > 0
    }
  IN
  design_secretmem_oubliette_t_4640
      \in design_secretmem_oubliette_s["alive"][
        design_secretmem_oubliette_p_4640
      ]
    /\ ~(design_secretmem_oubliette_s["ended"][
      design_secretmem_oubliette_p_4640
    ])
    /\ design_secretmem_oubliette_isExiting(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_4640
    ][
      design_secretmem_oubliette_t_4640
    ])
    /\ (IF design_secretmem_oubliette_k = 0
    THEN design_secretmem_oubliette_s'
      := design_secretmem_oubliette_go([
        design_secretmem_oubliette_s EXCEPT
          !["closing"] =
            [
              design_secretmem_oubliette_s["closing"] EXCEPT
                ![design_secretmem_oubliette_p_4640] = TRUE
            ]
      ], design_secretmem_oubliette_p_4640, design_secretmem_oubliette_t_4640, (design_secretmem_oubliette_Exiting(1)),
      (design_secretmem_oubliette_Ok))
    ELSE IF design_secretmem_oubliette_k = 1
    THEN IF design_secretmem_oubliette_owner = -1
      \/ design_secretmem_oubliette_MUTATION
        = design_secretmem_oubliette_UnlockedHeaders
    THEN design_secretmem_oubliette_s'
      := design_secretmem_oubliette_go([
        design_secretmem_oubliette_s EXCEPT
          !["lock"] =
            [
              design_secretmem_oubliette_s["lock"] EXCEPT
                ![design_secretmem_oubliette_p_4640] =
                  design_secretmem_oubliette_t_4640
            ]
      ], design_secretmem_oubliette_p_4640, design_secretmem_oubliette_t_4640, (design_secretmem_oubliette_Exiting(2)),
      (design_secretmem_oubliette_Ok))
    ELSE IF design_secretmem_oubliette_MUTATION
      = design_secretmem_oubliette_BlockingExitLock
    THEN design_secretmem_oubliette_owner = design_secretmem_oubliette_t_4640
      /\ design_secretmem_oubliette_s'
        := design_secretmem_oubliette_flag(design_secretmem_oubliette_s, TRUE, "selfDeadlock")
    ELSE IF design_secretmem_oubliette_s["trylocks"][
      design_secretmem_oubliette_p_4640
    ]
      + 1
      >= design_secretmem_oubliette_MAX_TRYLOCK
    THEN design_secretmem_oubliette_s'
      := design_secretmem_oubliette_endProcess([
        design_secretmem_oubliette_s EXCEPT
          !["exitFailed"] = TRUE
      ], design_secretmem_oubliette_p_4640)
    ELSE design_secretmem_oubliette_s'
      := [
        design_secretmem_oubliette_s EXCEPT
          !["trylocks"] =
            [
              design_secretmem_oubliette_s["trylocks"] EXCEPT
                ![design_secretmem_oubliette_p_4640] =
                  design_secretmem_oubliette_s["trylocks"][
                    design_secretmem_oubliette_p_4640
                  ]
                    + 1
            ]
      ]
    ELSE design_secretmem_oubliette_s'
      := design_secretmem_oubliette_endProcess([
        [
          [
            [
              design_secretmem_oubliette_s EXCEPT
                !["mem"] =
                  [
                    design_secretmem_oubliette_s["mem"] EXCEPT
                      ![design_secretmem_oubliette_p_4640] =
                        [
                          design_secretmem_oubliette_sl_4599 \in
                            design_secretmem_oubliette_SLOT_IDS |->
                            IF design_secretmem_oubliette_sl_4599
                              \in design_secretmem_oubliette_unheld
                            THEN 0
                            ELSE design_secretmem_oubliette_s["mem"][
                              design_secretmem_oubliette_p_4640
                            ][
                              design_secretmem_oubliette_sl_4599
                            ]
                        ]
                  ]
            ] EXCEPT
              !["erased"] =
                design_secretmem_oubliette_s["erased"]
                  \union design_secretmem_oubliette_wipedSecrets
          ] EXCEPT
            !["reported"] =
              design_secretmem_oubliette_s["reported"]
                \union design_secretmem_oubliette_heldSecrets
        ] EXCEPT
          !["lock"] =
            [
              design_secretmem_oubliette_s["lock"] EXCEPT
                ![design_secretmem_oubliette_p_4640] = -1
            ]
      ], design_secretmem_oubliette_p_4640))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_doRelease(design_secretmem_oubliette_st_2310, design_secretmem_oubliette_p_2310,
design_secretmem_oubliette_t_2310, design_secretmem_oubliette_tok_2310, design_secretmem_oubliette_hd_2310) ==
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_sl == design_secretmem_oubliette_tok_2310["slot"]
  IN
  IF design_secretmem_oubliette_tokState(design_secretmem_oubliette_hd_2310, design_secretmem_oubliette_tok_2310)
    = design_secretmem_oubliette_Stale
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2310, design_secretmem_oubliette_p_2310,
  design_secretmem_oubliette_t_2310, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Stale))
  ELSE IF ~(design_secretmem_oubliette_sl
      \in design_secretmem_oubliette_st_2310["holds"][
        design_secretmem_oubliette_p_2310
      ][
        design_secretmem_oubliette_t_2310
      ])
    /\ design_secretmem_oubliette_MUTATION
      /= design_secretmem_oubliette_DoubleRelease
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2310, design_secretmem_oubliette_p_2310,
  design_secretmem_oubliette_t_2310, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_NoHolder))
  ELSE IF design_secretmem_oubliette_hd_2310["holders"] = 0
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2310, design_secretmem_oubliette_p_2310,
  design_secretmem_oubliette_t_2310, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_NoHolder))
  ELSE LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_n ==
    design_secretmem_oubliette_hd_2310["holders"] - 1
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st1 ==
    design_secretmem_oubliette_flag((design_secretmem_oubliette_crossed(design_secretmem_oubliette_st_2310,
    (design_secretmem_oubliette_h(design_secretmem_oubliette_st_2310, design_secretmem_oubliette_p_2310,
    (design_secretmem_oubliette_sl))), design_secretmem_oubliette_tok_2310)), (design_secretmem_oubliette_n
      < 0), "underflow")
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st2 ==
    [
      (design_secretmem_oubliette_st1) EXCEPT
        !["holds"] =
          design_secretmem_oubliette_upd((design_secretmem_oubliette_st1)[
            "holds"
          ], design_secretmem_oubliette_p_2310, design_secretmem_oubliette_t_2310,
          ((design_secretmem_oubliette_st1)["holds"][
            design_secretmem_oubliette_p_2310
          ][
            design_secretmem_oubliette_t_2310
          ]
            \ {(design_secretmem_oubliette_sl)}))
    ]
  IN
  IF (design_secretmem_oubliette_hd_2310["state"]
        = design_secretmem_oubliette_Dead
      /\ design_secretmem_oubliette_n = 0)
    /\ design_secretmem_oubliette_hd_2310["writer"] = -1
  THEN design_secretmem_oubliette_toWiper((design_secretmem_oubliette_st2), design_secretmem_oubliette_p_2310,
  design_secretmem_oubliette_t_2310, (design_secretmem_oubliette_sl), [
    design_secretmem_oubliette_hd_2310 EXCEPT
      !["holders"] = 0
  ])
  ELSE design_secretmem_oubliette_go((design_secretmem_oubliette_writeHdr((design_secretmem_oubliette_st2),
  design_secretmem_oubliette_p_2310, (design_secretmem_oubliette_sl), [
    design_secretmem_oubliette_hd_2310 EXCEPT
      !["holders"] = design_secretmem_oubliette_n
  ], design_secretmem_oubliette_t_2310)), design_secretmem_oubliette_p_2310, design_secretmem_oubliette_t_2310,
  (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, Bool) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_doEndWrite(design_secretmem_oubliette_st_2454, design_secretmem_oubliette_p_2454,
design_secretmem_oubliette_t_2454, design_secretmem_oubliette_tok_2454, design_secretmem_oubliette_hd_2454,
design_secretmem_oubliette_success_2454) ==
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_sl == design_secretmem_oubliette_tok_2454["slot"]
  IN
  IF design_secretmem_oubliette_tokState(design_secretmem_oubliette_hd_2454, design_secretmem_oubliette_tok_2454)
    = design_secretmem_oubliette_Stale
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2454, design_secretmem_oubliette_p_2454,
  design_secretmem_oubliette_t_2454, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Stale))
  ELSE IF design_secretmem_oubliette_hd_2454["writer"]
    /= design_secretmem_oubliette_t_2454
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2454, design_secretmem_oubliette_p_2454,
  design_secretmem_oubliette_t_2454, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_NoHolder))
  ELSE IF design_secretmem_oubliette_hd_2454["state"]
    = design_secretmem_oubliette_Dead
  THEN IF design_secretmem_oubliette_hd_2454["holders"] = 0
  THEN design_secretmem_oubliette_toWiper(design_secretmem_oubliette_st_2454, design_secretmem_oubliette_p_2454,
  design_secretmem_oubliette_t_2454, (design_secretmem_oubliette_sl), [
    design_secretmem_oubliette_hd_2454 EXCEPT
      !["writer"] = -1
  ])
  ELSE design_secretmem_oubliette_go((design_secretmem_oubliette_writeHdr(design_secretmem_oubliette_st_2454,
  design_secretmem_oubliette_p_2454, (design_secretmem_oubliette_sl), [
    design_secretmem_oubliette_hd_2454 EXCEPT
      !["writer"] = -1
  ], design_secretmem_oubliette_t_2454)), design_secretmem_oubliette_p_2454, design_secretmem_oubliette_t_2454,
  (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Destroyed))
  ELSE IF design_secretmem_oubliette_success_2454
  THEN LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st1 ==
    design_secretmem_oubliette_flag(design_secretmem_oubliette_st_2454, ((design_secretmem_oubliette_h(design_secretmem_oubliette_st_2454,
    design_secretmem_oubliette_p_2454, (design_secretmem_oubliette_sl)))[
      "state"
    ]
      = design_secretmem_oubliette_Filled), "filledTwice")
  IN
  design_secretmem_oubliette_go((design_secretmem_oubliette_writeHdr((design_secretmem_oubliette_st1),
  design_secretmem_oubliette_p_2454, (design_secretmem_oubliette_sl), [
    [
      design_secretmem_oubliette_hd_2454 EXCEPT
        !["state"] = design_secretmem_oubliette_Filled
    ] EXCEPT
      !["writer"] = -1
  ], design_secretmem_oubliette_t_2454)), design_secretmem_oubliette_p_2454, design_secretmem_oubliette_t_2454,
  (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Ok))
  ELSE LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st1 ==
    [
      design_secretmem_oubliette_st_2454 EXCEPT
        !["mem"] =
          design_secretmem_oubliette_upd(design_secretmem_oubliette_st_2454[
            "mem"
          ], design_secretmem_oubliette_p_2454, (design_secretmem_oubliette_sl),
          0)
    ]
  IN
  design_secretmem_oubliette_go((design_secretmem_oubliette_writeHdr((design_secretmem_oubliette_st1),
  design_secretmem_oubliette_p_2454, (design_secretmem_oubliette_sl), [
    [
      design_secretmem_oubliette_hd_2454 EXCEPT
        !["state"] = design_secretmem_oubliette_Empty
    ] EXCEPT
      !["writer"] = -1
  ], design_secretmem_oubliette_t_2454)), design_secretmem_oubliette_p_2454, design_secretmem_oubliette_t_2454,
  (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, { creation: Int, epoch: Int, slot: Int }, { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_doDestroy(design_secretmem_oubliette_st_2613, design_secretmem_oubliette_p_2613,
design_secretmem_oubliette_t_2613, design_secretmem_oubliette_tok_2613, design_secretmem_oubliette_hd_2613) ==
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_sl == design_secretmem_oubliette_tok_2613["slot"]
  IN
  LET (*
    @type: (() => AlreadyFilled({ tag: Str }) | Busy({ tag: Str }) | Child({ tag: Str }) | Closing({ tag: Str }) | Destroyed({ tag: Str }) | Exhausted({ tag: Str }) | IsEmpty({ tag: Str }) | Lost({ tag: Str }) | NoHolder({ tag: Str }) | Ok({ tag: Str }) | Stale({ tag: Str }));
  *)
  design_secretmem_oubliette_ts ==
    design_secretmem_oubliette_tokState(design_secretmem_oubliette_hd_2613, design_secretmem_oubliette_tok_2613)
  IN
  IF design_secretmem_oubliette_ts = design_secretmem_oubliette_Stale
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2613, design_secretmem_oubliette_p_2613,
  design_secretmem_oubliette_t_2613, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Stale))
  ELSE IF design_secretmem_oubliette_ts = design_secretmem_oubliette_Destroyed
  THEN design_secretmem_oubliette_go(design_secretmem_oubliette_st_2613, design_secretmem_oubliette_p_2613,
  design_secretmem_oubliette_t_2613, (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Ok))
  ELSE IF design_secretmem_oubliette_MUTATION
    = design_secretmem_oubliette_WipeOnDestroy
  THEN LET (*
    @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
  *)
  design_secretmem_oubliette_cur ==
    design_secretmem_oubliette_h(design_secretmem_oubliette_st_2613, design_secretmem_oubliette_p_2613,
    (design_secretmem_oubliette_sl))
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st1 ==
    design_secretmem_oubliette_flag((design_secretmem_oubliette_crossed(design_secretmem_oubliette_st_2613,
    (design_secretmem_oubliette_cur), design_secretmem_oubliette_tok_2613)), (design_secretmem_oubliette_inUse(design_secretmem_oubliette_st_2613,
    design_secretmem_oubliette_p_2613, (design_secretmem_oubliette_sl))), "wipedUnderHolder")
  IN
  LET (*
    @type: (() => Int);
  *)
  design_secretmem_oubliette_m ==
    (design_secretmem_oubliette_st1)["mem"][design_secretmem_oubliette_p_2613][
      (design_secretmem_oubliette_sl)
    ]
  IN
  LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st2 ==
    [
      [
        (design_secretmem_oubliette_st1) EXCEPT
          !["mem"] =
            design_secretmem_oubliette_upd((design_secretmem_oubliette_st1)[
              "mem"
            ], design_secretmem_oubliette_p_2613, (design_secretmem_oubliette_sl),
            0)
      ] EXCEPT
        !["erased"] =
          IF design_secretmem_oubliette_m > 0
          THEN (design_secretmem_oubliette_st1)["erased"]
            \union {(design_secretmem_oubliette_m)}
          ELSE (design_secretmem_oubliette_st1)["erased"]
    ]
  IN
  design_secretmem_oubliette_go((design_secretmem_oubliette_writeHdr((design_secretmem_oubliette_st2),
  design_secretmem_oubliette_p_2613, (design_secretmem_oubliette_sl), [
    (design_secretmem_oubliette_FREE_HEADER) EXCEPT
      !["epoch"] = design_secretmem_oubliette_hd_2613["epoch"]
  ], design_secretmem_oubliette_t_2613)), design_secretmem_oubliette_p_2613, design_secretmem_oubliette_t_2613,
  (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Ok))
  ELSE LET (*
    @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
  *)
  design_secretmem_oubliette_st1 ==
    design_secretmem_oubliette_crossed(design_secretmem_oubliette_st_2613, (design_secretmem_oubliette_h(design_secretmem_oubliette_st_2613,
    design_secretmem_oubliette_p_2613, (design_secretmem_oubliette_sl))), design_secretmem_oubliette_tok_2613)
  IN
  IF design_secretmem_oubliette_hd_2613["holders"] = 0
    /\ design_secretmem_oubliette_hd_2613["writer"] = -1
  THEN design_secretmem_oubliette_toWiper((design_secretmem_oubliette_st1), design_secretmem_oubliette_p_2613,
  design_secretmem_oubliette_t_2613, (design_secretmem_oubliette_sl), design_secretmem_oubliette_hd_2613)
  ELSE design_secretmem_oubliette_go((design_secretmem_oubliette_writeHdr((design_secretmem_oubliette_st1),
  design_secretmem_oubliette_p_2613, (design_secretmem_oubliette_sl), [
    design_secretmem_oubliette_hd_2613 EXCEPT
      !["state"] = design_secretmem_oubliette_Dead
  ], design_secretmem_oubliette_t_2613)), design_secretmem_oubliette_p_2613, design_secretmem_oubliette_t_2613,
  (design_secretmem_oubliette_Idle), (design_secretmem_oubliette_Ok))

(*
  @type: (({ alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) }, Int, Int, OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int }, Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
*)
design_secretmem_oubliette_commitOp(design_secretmem_oubliette_st_3134, design_secretmem_oubliette_p_3134,
design_secretmem_oubliette_t_3134, design_secretmem_oubliette_op_3134, design_secretmem_oubliette_hd_3134,
design_secretmem_oubliette_sl_3134) ==
  CASE VariantTag(design_secretmem_oubliette_op_3134) = "OCreate"
      -> LET (*
        @type: (({ tag: Str }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA0(design_secretmem_oubliette___3099) ==
        design_secretmem_oubliette_doCreate(design_secretmem_oubliette_st_3134, design_secretmem_oubliette_p_3134,
        design_secretmem_oubliette_t_3134, design_secretmem_oubliette_sl_3134)
      IN
      __QUINT_LAMBDA0((VariantGetUnsafe("OCreate", design_secretmem_oubliette_op_3134)))
    [] VariantTag(design_secretmem_oubliette_op_3134) = "OAcquire"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA1(design_secretmem_oubliette_k_3102) ==
        design_secretmem_oubliette_doAcquire(design_secretmem_oubliette_st_3134,
        design_secretmem_oubliette_p_3134, design_secretmem_oubliette_t_3134, design_secretmem_oubliette_k_3102,
        design_secretmem_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA1((VariantGetUnsafe("OAcquire", design_secretmem_oubliette_op_3134)))
    [] VariantTag(design_secretmem_oubliette_op_3134) = "OAcquireFresh"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA2(design_secretmem_oubliette_k_3105) ==
        design_secretmem_oubliette_doStartWrite(design_secretmem_oubliette_st_3134,
        design_secretmem_oubliette_p_3134, design_secretmem_oubliette_t_3134, design_secretmem_oubliette_k_3105,
        design_secretmem_oubliette_hd_3134, (design_secretmem_oubliette_Idle))
      IN
      __QUINT_LAMBDA2((VariantGetUnsafe("OAcquireFresh", design_secretmem_oubliette_op_3134)))
    [] VariantTag(design_secretmem_oubliette_op_3134) = "OFillStart"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA3(design_secretmem_oubliette_k_3108) ==
        design_secretmem_oubliette_doStartWrite(design_secretmem_oubliette_st_3134,
        design_secretmem_oubliette_p_3134, design_secretmem_oubliette_t_3134, design_secretmem_oubliette_k_3108,
        design_secretmem_oubliette_hd_3134, (design_secretmem_oubliette_Fill([tok |->
            design_secretmem_oubliette_k_3108,
          written |-> FALSE])))
      IN
      __QUINT_LAMBDA3((VariantGetUnsafe("OFillStart", design_secretmem_oubliette_op_3134)))
    [] VariantTag(design_secretmem_oubliette_op_3134) = "ORelease"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA4(design_secretmem_oubliette_k_3111) ==
        design_secretmem_oubliette_doRelease(design_secretmem_oubliette_st_3134,
        design_secretmem_oubliette_p_3134, design_secretmem_oubliette_t_3134, design_secretmem_oubliette_k_3111,
        design_secretmem_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA4((VariantGetUnsafe("ORelease", design_secretmem_oubliette_op_3134)))
    [] VariantTag(design_secretmem_oubliette_op_3134) = "OWriteEnd"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA5(design_secretmem_oubliette_k_3114) ==
        design_secretmem_oubliette_doRelease(design_secretmem_oubliette_st_3134,
        design_secretmem_oubliette_p_3134, design_secretmem_oubliette_t_3134, design_secretmem_oubliette_k_3114,
        design_secretmem_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA5((VariantGetUnsafe("OWriteEnd", design_secretmem_oubliette_op_3134)))
    [] VariantTag(design_secretmem_oubliette_op_3134) = "OReleaseFresh"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA6(design_secretmem_oubliette_k_3117) ==
        design_secretmem_oubliette_doEndWrite(design_secretmem_oubliette_st_3134,
        design_secretmem_oubliette_p_3134, design_secretmem_oubliette_t_3134, design_secretmem_oubliette_k_3117,
        design_secretmem_oubliette_hd_3134, (design_secretmem_oubliette_MUTATION
            = design_secretmem_oubliette_PlainFreshRelease
          \/ design_secretmem_oubliette_st_3134["verdict"][
            design_secretmem_oubliette_p_3134
          ][
            design_secretmem_oubliette_k_3117["slot"]
          ]))
      IN
      __QUINT_LAMBDA6((VariantGetUnsafe("OReleaseFresh", design_secretmem_oubliette_op_3134)))
    [] VariantTag(design_secretmem_oubliette_op_3134) = "OFillEnd"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA7(design_secretmem_oubliette_k_3120) ==
        design_secretmem_oubliette_doEndWrite(design_secretmem_oubliette_st_3134,
        design_secretmem_oubliette_p_3134, design_secretmem_oubliette_t_3134, design_secretmem_oubliette_k_3120,
        design_secretmem_oubliette_hd_3134, (design_secretmem_oubliette_st_3134[
          "mem"
        ][
          design_secretmem_oubliette_p_3134
        ][
          design_secretmem_oubliette_k_3120["slot"]
        ]
          > 0))
      IN
      __QUINT_LAMBDA7((VariantGetUnsafe("OFillEnd", design_secretmem_oubliette_op_3134)))
    [] VariantTag(design_secretmem_oubliette_op_3134) = "ODestroy"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA8(design_secretmem_oubliette_k_3123) ==
        design_secretmem_oubliette_doDestroy(design_secretmem_oubliette_st_3134,
        design_secretmem_oubliette_p_3134, design_secretmem_oubliette_t_3134, design_secretmem_oubliette_k_3123,
        design_secretmem_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA8((VariantGetUnsafe("ODestroy", design_secretmem_oubliette_op_3134)))
    [] VariantTag(design_secretmem_oubliette_op_3134) = "OExport"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA9(design_secretmem_oubliette_k_3126) ==
        design_secretmem_oubliette_doExport(design_secretmem_oubliette_st_3134, design_secretmem_oubliette_p_3134,
        design_secretmem_oubliette_t_3134, design_secretmem_oubliette_k_3126, design_secretmem_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA9((VariantGetUnsafe("OExport", design_secretmem_oubliette_op_3134)))
    [] VariantTag(design_secretmem_oubliette_op_3134) = "OWriteStart"
      -> LET (*
        @type: (({ creation: Int, epoch: Int, slot: Int }) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA10(design_secretmem_oubliette_k_3129) ==
        LET (*
          @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
        *)
        design_secretmem_oubliette_st1 ==
          design_secretmem_oubliette_doAcquire(design_secretmem_oubliette_st_3134,
          design_secretmem_oubliette_p_3134, design_secretmem_oubliette_t_3134, design_secretmem_oubliette_k_3129,
          design_secretmem_oubliette_hd_3134)
        IN
        IF (design_secretmem_oubliette_st1)["lastOk"]
        THEN design_secretmem_oubliette_go((design_secretmem_oubliette_st1), design_secretmem_oubliette_p_3134,
        design_secretmem_oubliette_t_3134, (design_secretmem_oubliette_Writing([tok |->
            design_secretmem_oubliette_k_3129])), (design_secretmem_oubliette_Ok))
        ELSE design_secretmem_oubliette_st1
      IN
      __QUINT_LAMBDA10((VariantGetUnsafe("OWriteStart", design_secretmem_oubliette_op_3134)))
    [] VariantTag(design_secretmem_oubliette_op_3134) = "OFree"
      -> LET (*
        @type: ((Int) => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      __QUINT_LAMBDA11(design_secretmem_oubliette_x_3132) ==
        design_secretmem_oubliette_doFree(design_secretmem_oubliette_st_3134, design_secretmem_oubliette_p_3134,
        design_secretmem_oubliette_t_3134, design_secretmem_oubliette_x_3132, design_secretmem_oubliette_hd_3134)
      IN
      __QUINT_LAMBDA11((VariantGetUnsafe("OFree", design_secretmem_oubliette_op_3134)))

(*
  @type: ((Int, Int, OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int })) => Bool);
*)
design_secretmem_oubliette_enter(design_secretmem_oubliette_p_1693, design_secretmem_oubliette_t_1693,
design_secretmem_oubliette_op_1693) ==
  \E design_secretmem_oubliette_sl \in design_secretmem_oubliette_SLOT_IDS:
    design_secretmem_oubliette_t_1693
        \in design_secretmem_oubliette_s["alive"][
          design_secretmem_oubliette_p_1693
        ]
      /\ ~(design_secretmem_oubliette_s["ended"][
        design_secretmem_oubliette_p_1693
      ])
      /\ (IF ~(design_secretmem_oubliette_s["armed"][
          design_secretmem_oubliette_p_1693
        ])
        /\ design_secretmem_oubliette_MUTATION
          /= design_secretmem_oubliette_NoChildCheck
      THEN design_secretmem_oubliette_s'
        := design_secretmem_oubliette_go(design_secretmem_oubliette_s, design_secretmem_oubliette_p_1693,
        design_secretmem_oubliette_t_1693, design_secretmem_oubliette_s["pc"][
          design_secretmem_oubliette_p_1693
        ][
          design_secretmem_oubliette_t_1693
        ], (design_secretmem_oubliette_Child))
      ELSE IF design_secretmem_oubliette_ATOMIC
      THEN design_secretmem_oubliette_s["lock"][
          design_secretmem_oubliette_p_1693
        ]
          = -1
        /\ (design_secretmem_oubliette_op_1693
            /= design_secretmem_oubliette_OCreate
          \/ (design_secretmem_oubliette_s["nextCreation"]
              < design_secretmem_oubliette_MAX_CREATIONS
            /\ (design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_1693,
            design_secretmem_oubliette_sl))[
              "state"
            ]
              = design_secretmem_oubliette_Free))
        /\ design_secretmem_oubliette_s'
          := design_secretmem_oubliette_unlockIn((design_secretmem_oubliette_commitOp([
            design_secretmem_oubliette_s EXCEPT
              !["lock"] =
                [
                  design_secretmem_oubliette_s["lock"] EXCEPT
                    ![design_secretmem_oubliette_p_1693] =
                      design_secretmem_oubliette_t_1693
                ]
          ], design_secretmem_oubliette_p_1693, design_secretmem_oubliette_t_1693,
          design_secretmem_oubliette_op_1693, (design_secretmem_oubliette_h(design_secretmem_oubliette_s,
          design_secretmem_oubliette_p_1693, (design_secretmem_oubliette_opSlot(design_secretmem_oubliette_op_1693)))),
          design_secretmem_oubliette_sl)), design_secretmem_oubliette_p_1693)
      ELSE IF design_secretmem_oubliette_MUTATION
        = design_secretmem_oubliette_UnlockedHeaders
      THEN design_secretmem_oubliette_s'
        := design_secretmem_oubliette_go(design_secretmem_oubliette_s, design_secretmem_oubliette_p_1693,
        design_secretmem_oubliette_t_1693, (design_secretmem_oubliette_InCore([op |->
            design_secretmem_oubliette_op_1693,
          snap |->
            design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_1693,
            (design_secretmem_oubliette_opSlot(design_secretmem_oubliette_op_1693)))])),
        (design_secretmem_oubliette_Ok))
      ELSE design_secretmem_oubliette_s["lock"][
          design_secretmem_oubliette_p_1693
        ]
          = -1
        /\ design_secretmem_oubliette_s'
          := [
            (design_secretmem_oubliette_go(design_secretmem_oubliette_s, design_secretmem_oubliette_p_1693,
            design_secretmem_oubliette_t_1693, (design_secretmem_oubliette_InCore([op |->
                design_secretmem_oubliette_op_1693,
              snap |->
                design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_1693,
                (design_secretmem_oubliette_opSlot(design_secretmem_oubliette_op_1693)))])),
            (design_secretmem_oubliette_Ok))) EXCEPT
              !["lock"] =
                [
                  design_secretmem_oubliette_s["lock"] EXCEPT
                    ![design_secretmem_oubliette_p_1693] =
                      design_secretmem_oubliette_t_1693
                ]
          ])

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_commit(design_secretmem_oubliette_p_3249, design_secretmem_oubliette_t_3249) ==
  \E design_secretmem_oubliette_sl \in design_secretmem_oubliette_SLOT_IDS:
    LET (*
      @type: (() => Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }));
    *)
    design_secretmem_oubliette_x ==
      design_secretmem_oubliette_s["pc"][design_secretmem_oubliette_p_3249][
        design_secretmem_oubliette_t_3249
      ]
    IN
    LET (*
      @type: (() => { op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } });
    *)
    design_secretmem_oubliette_c ==
      design_secretmem_oubliette_coreOf((design_secretmem_oubliette_x))
    IN
    LET (*
      @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
    *)
    design_secretmem_oubliette_hd ==
      IF design_secretmem_oubliette_MUTATION
        = design_secretmem_oubliette_UnlockedHeaders
      THEN (design_secretmem_oubliette_c)["snap"]
      ELSE design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_3249,
      (design_secretmem_oubliette_opSlot((design_secretmem_oubliette_c)["op"])))
    IN
    design_secretmem_oubliette_t_3249
        \in design_secretmem_oubliette_s["alive"][
          design_secretmem_oubliette_p_3249
        ]
      /\ ~(design_secretmem_oubliette_s["ended"][
        design_secretmem_oubliette_p_3249
      ])
      /\ design_secretmem_oubliette_isInCore((design_secretmem_oubliette_x))
      /\ (design_secretmem_oubliette_MUTATION
          = design_secretmem_oubliette_UnlockedHeaders
        \/ design_secretmem_oubliette_s["lock"][
          design_secretmem_oubliette_p_3249
        ]
          = design_secretmem_oubliette_t_3249)
      /\ ((design_secretmem_oubliette_c)["op"]
          /= design_secretmem_oubliette_OCreate
        \/ (design_secretmem_oubliette_s["nextCreation"]
            < design_secretmem_oubliette_MAX_CREATIONS
          /\ (design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_3249,
          design_secretmem_oubliette_sl))[
            "state"
          ]
            = design_secretmem_oubliette_Free))
      /\ (LET (*
        @type: (() => { alive: (Int -> Set(Int)), armed: (Int -> Bool), bad: Set(Str), closing: (Int -> Bool), ended: (Int -> Bool), epochs: (Int -> Int), erased: Set(Int), exitFailed: Bool, exports: Set(Int), hdr: (Int -> (Int -> { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int })), heap: Set(Int), holds: (Int -> (Int -> Set(Int))), lastOk: Bool, lock: (Int -> Int), mem: (Int -> (Int -> Int)), nextCreation: Int, nextSecret: Int, pc: (Int -> (Int -> Compute({ frame: Int, input: { creation: Int, epoch: Int, slot: Int }, output: { creation: Int, epoch: Int, slot: Int } }) | Done({ tag: Str }) | Exiting(Int) | Fill({ tok: { creation: Int, epoch: Int, slot: Int }, written: Bool }) | Idle({ tag: Str }) | InCore({ op: OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }), snap: { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int } }) | Wipe({ creation: Int, slot: Int }) | Writing({ tok: { creation: Int, epoch: Int, slot: Int } }))), reported: Set(Int), residue: Set(Int), sent: Set(Int), tokens: (Int -> Set({ creation: Int, epoch: Int, slot: Int })), trylocks: (Int -> Int), verdict: (Int -> (Int -> Bool)) });
      *)
      design_secretmem_oubliette_st1 ==
        design_secretmem_oubliette_commitOp(design_secretmem_oubliette_s, design_secretmem_oubliette_p_3249,
        design_secretmem_oubliette_t_3249, (design_secretmem_oubliette_c)["op"],
        (design_secretmem_oubliette_hd), design_secretmem_oubliette_sl)
      IN
      design_secretmem_oubliette_s'
        := design_secretmem_oubliette_unlock((design_secretmem_oubliette_flag((design_secretmem_oubliette_st1),
        (~(design_secretmem_oubliette_s["armed"][
            design_secretmem_oubliette_p_3249
          ])
          /\ (design_secretmem_oubliette_st1)["lastOk"]), "childInherited")), design_secretmem_oubliette_p_3249))

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_startOp(design_secretmem_oubliette_p_1773, design_secretmem_oubliette_t_1773) ==
  \E design_secretmem_oubliette_tok \in design_secretmem_oubliette_s["tokens"][
    design_secretmem_oubliette_p_1773
  ]:
    \E design_secretmem_oubliette_kind \in 0 .. 7:
      design_secretmem_oubliette_s["pc"][design_secretmem_oubliette_p_1773][
          design_secretmem_oubliette_t_1773
        ]
          = design_secretmem_oubliette_Idle
        /\ (LET (*
          @type: (() => OAcquire({ creation: Int, epoch: Int, slot: Int }) | OAcquireFresh({ creation: Int, epoch: Int, slot: Int }) | OCreate({ tag: Str }) | ODestroy({ creation: Int, epoch: Int, slot: Int }) | OExport({ creation: Int, epoch: Int, slot: Int }) | OFillEnd({ creation: Int, epoch: Int, slot: Int }) | OFillStart({ creation: Int, epoch: Int, slot: Int }) | OFree(Int) | ORelease({ creation: Int, epoch: Int, slot: Int }) | OReleaseFresh({ creation: Int, epoch: Int, slot: Int }) | OWriteEnd({ creation: Int, epoch: Int, slot: Int }) | OWriteStart({ creation: Int, epoch: Int, slot: Int }));
        *)
        design_secretmem_oubliette_op ==
          IF design_secretmem_oubliette_kind = 0
          THEN design_secretmem_oubliette_OCreate
          ELSE IF design_secretmem_oubliette_kind = 1
          THEN design_secretmem_oubliette_OAcquire(design_secretmem_oubliette_tok)
          ELSE IF design_secretmem_oubliette_kind = 2
          THEN design_secretmem_oubliette_OAcquireFresh(design_secretmem_oubliette_tok)
          ELSE IF design_secretmem_oubliette_kind = 3
          THEN design_secretmem_oubliette_ORelease(design_secretmem_oubliette_tok)
          ELSE IF design_secretmem_oubliette_kind = 4
          THEN design_secretmem_oubliette_ODestroy(design_secretmem_oubliette_tok)
          ELSE IF design_secretmem_oubliette_kind = 5
          THEN design_secretmem_oubliette_OFillStart(design_secretmem_oubliette_tok)
          ELSE IF design_secretmem_oubliette_kind = 6
          THEN design_secretmem_oubliette_OExport(design_secretmem_oubliette_tok)
          ELSE design_secretmem_oubliette_OWriteStart(design_secretmem_oubliette_tok)
        IN
        design_secretmem_oubliette_enter(design_secretmem_oubliette_p_1773, design_secretmem_oubliette_t_1773,
        (design_secretmem_oubliette_op)))

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_freeAfterWipe(design_secretmem_oubliette_p_3414, design_secretmem_oubliette_t_3414) ==
  LET (*
    @type: (() => { creation: Int, slot: Int });
  *)
  design_secretmem_oubliette_w ==
    design_secretmem_oubliette_wipeOf(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3414
    ][
      design_secretmem_oubliette_t_3414
    ])
  IN
  design_secretmem_oubliette_isWipe(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3414
    ][
      design_secretmem_oubliette_t_3414
    ])
    /\ (design_secretmem_oubliette_w)["creation"] = -2
    /\ design_secretmem_oubliette_enter(design_secretmem_oubliette_p_3414, design_secretmem_oubliette_t_3414,
    (design_secretmem_oubliette_OFree((design_secretmem_oubliette_w)["slot"])))

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_fillEnd(design_secretmem_oubliette_p_3579, design_secretmem_oubliette_t_3579) ==
  LET (*
    @type: (() => { tok: { creation: Int, epoch: Int, slot: Int }, written: Bool });
  *)
  design_secretmem_oubliette_f ==
    design_secretmem_oubliette_fillOf(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3579
    ][
      design_secretmem_oubliette_t_3579
    ])
  IN
  design_secretmem_oubliette_isFill(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3579
    ][
      design_secretmem_oubliette_t_3579
    ])
    /\ (design_secretmem_oubliette_f)["written"]
    /\ design_secretmem_oubliette_enter(design_secretmem_oubliette_p_3579, design_secretmem_oubliette_t_3579,
    (design_secretmem_oubliette_OFillEnd((design_secretmem_oubliette_f)["tok"])))

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_releaseFresh(design_secretmem_oubliette_p_3885, design_secretmem_oubliette_t_3885) ==
  \E design_secretmem_oubliette_sl \in design_secretmem_oubliette_SLOT_IDS:
    LET (*
      @type: (() => { creation: Int, epoch: Int, holders: Int, state: Dead({ tag: Str }) | Empty({ tag: Str }) | Filled({ tag: Str }) | Filling({ tag: Str }) | Free({ tag: Str }) | Wiping({ tag: Str }), writer: Int });
    *)
    design_secretmem_oubliette_hd ==
      design_secretmem_oubliette_h(design_secretmem_oubliette_s, design_secretmem_oubliette_p_3885,
      design_secretmem_oubliette_sl)
    IN
    design_secretmem_oubliette_s["pc"][design_secretmem_oubliette_p_3885][
        design_secretmem_oubliette_t_3885
      ]
        = design_secretmem_oubliette_Idle
      /\ (design_secretmem_oubliette_hd)["writer"]
        = design_secretmem_oubliette_t_3885
      /\ (design_secretmem_oubliette_hd)["state"]
        = design_secretmem_oubliette_Filling
      /\ design_secretmem_oubliette_enter(design_secretmem_oubliette_p_3885, design_secretmem_oubliette_t_3885,
      (design_secretmem_oubliette_OReleaseFresh([slot |->
          design_secretmem_oubliette_sl,
        epoch |-> (design_secretmem_oubliette_hd)["epoch"],
        creation |-> (design_secretmem_oubliette_hd)["creation"]])))

(*
  @type: ((Int, Int) => Bool);
*)
design_secretmem_oubliette_writeEnd(design_secretmem_oubliette_p_3993, design_secretmem_oubliette_t_3993) ==
  design_secretmem_oubliette_isWriting(design_secretmem_oubliette_s["pc"][
      design_secretmem_oubliette_p_3993
    ][
      design_secretmem_oubliette_t_3993
    ])
    /\ design_secretmem_oubliette_enter(design_secretmem_oubliette_p_3993, design_secretmem_oubliette_t_3993,
    (design_secretmem_oubliette_OWriteEnd((design_secretmem_oubliette_writingOf(design_secretmem_oubliette_s[
      "pc"
    ][
      design_secretmem_oubliette_p_3993
    ][
      design_secretmem_oubliette_t_3993
    ])))))

(*
  @type: (() => Bool);
*)
design_secretmem_oubliette_step ==
  \E design_secretmem_oubliette_p \in design_secretmem_oubliette_ACTIVE:
    \E design_secretmem_oubliette_t \in design_secretmem_oubliette_THREAD_IDS:
      design_secretmem_oubliette_startOp(design_secretmem_oubliette_p, design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_commit(design_secretmem_oubliette_p, design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_wipe(design_secretmem_oubliette_p, design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_freeAfterWipe(design_secretmem_oubliette_p,
        design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_fillWrite(design_secretmem_oubliette_p, design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_fillEnd(design_secretmem_oubliette_p, design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_consumerStart(design_secretmem_oubliette_p,
        design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_consumerFinish(design_secretmem_oubliette_p,
        design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_releaseFresh(design_secretmem_oubliette_p,
        design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_writeChunk(design_secretmem_oubliette_p, design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_writeEnd(design_secretmem_oubliette_p, design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_fork(design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_rearm(design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_exitStart(design_secretmem_oubliette_p, design_secretmem_oubliette_t)
        \/ design_secretmem_oubliette_exitStep(design_secretmem_oubliette_p, design_secretmem_oubliette_t)

(*
  @type: (() => Bool);
*)
q_step == design_secretmem_oubliette_step

================================================================================
