-- Copyright 2026 The Fuchsia Authors
--
-- Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
-- <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
-- license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
-- This file may not be copied, modified, or distributed except according to
-- those terms.

module
prelude
public import Expected
import ArrayStep
import Anneal.AiPcc.MirBridge

namespace Proof

open Trusted.MirAst Trusted.MirSemantics Anneal.MirWp

private theorem admitted :
    BodyStaticAdmittedV2 Captured.program Captured.body_0 = true := by decide

private theorem uintBits {v : Val} (h : checkValV2 v (.int .i32 false) = true) :
    ∃ bits : BitVec 128, v = Spec.u32 bits ∧ bits.toNat < intWidthModulus .i32 := by
  have hScalar : ∃ bits : BitVec 128,
      v = Spec.u32 bits ∧ truncateBits .i32 bits = bits := by
    cases v with
    | boxPtr _ len => cases len <;> cases h
    | optionVal val => cases val <;> cases h
    | _ => first | exact checkVal_int_iff.mp h | cases h
  let ⟨bits, hv, hTr⟩ := hScalar
  refine ⟨bits, hv, ?_⟩
  have hNat := congrArg BitVec.toNat hTr
  rw [toNat_truncateBits] at hNat
  rw [← hNat]
  exact Nat.mod_lt _ (intWidth_modulus_pos .i32)

private theorem checkedArrayCells {v : Val}
    (h : checkValV2 v (.array (.int .i32 false) 3) = true) :
    ∃ x y z : Val, v = .array [x, y, z] ∧
      checkValV2 x (.int .i32 false) = true ∧
      checkValV2 y (.int .i32 false) = true ∧
      checkValV2 z (.int .i32 false) = true := by
  have hArray : ∃ vs : List Val, v = .array vs ∧
      (Nat.beq vs.length 3 &&
        checkValUniformV2 (fun x => checkValV2 x (.int .i32 false)) vs) = true := by
    cases v with
    | boxPtr _ len => cases len <;> cases h
    | optionVal val => cases val <;> cases h
    | _ => first | exact ⟨_, rfl, h⟩ | cases h
  let ⟨vs, hv, hCheck⟩ := hArray
  have hLen := Nat.eq_of_beq_eq_true (Anneal.AiPcc.bool_and_true_left hCheck)
  have hs := Anneal.AiPcc.bool_and_true_right hCheck
  cases vs with
  | nil => cases hLen
  | cons x rest =>
    cases rest with
    | nil => cases hLen
    | cons y rest =>
      cases rest with
      | nil => cases hLen
      | cons z rest =>
        cases rest with
        | cons w rest => cases hLen
        | nil =>
          change (checkValV2 x (.int .i32 false) &&
            (checkValV2 y (.int .i32 false) &&
              (checkValV2 z (.int .i32 false) && true))) = true at hs
          have hyz := Anneal.AiPcc.bool_and_true_right hs
          exact ⟨x, y, z, hv, Anneal.AiPcc.bool_and_true_left hs,
            Anneal.AiPcc.bool_and_true_left hyz,
            Anneal.AiPcc.bool_and_true_left (Anneal.AiPcc.bool_and_true_right hyz)⟩

private theorem argsMatch {q : Query} (valid : ValidEntryArgsV2 Captured.body_0 q) :
    ∃ a b c : BitVec 128, q.args = [Spec.arrayVal (a, b, c)] ∧
      a.toNat < intWidthModulus .i32 ∧ b.toNat < intWidthModulus .i32 ∧
      c.toNat < intWidthModulus .i32 := by
  have hArgs := valid.2.1
  change checkArgsMatchV2 q.args [.array (.int .i32 false) 3] = true at hArgs
  let ⟨v, hEq, hVal⟩ := checkArgsMatchV2_singleton_inv hArgs
  let ⟨x, y, z, hv, hx, hy, hz⟩ := checkedArrayCells hVal
  let ⟨a, hxa, ha⟩ := uintBits hx
  let ⟨b, hyb, hb⟩ := uintBits hy
  let ⟨c, hzc, hc⟩ := uintBits hz
  exact ⟨a, b, c, by rw [hEq, hv, hxa, hyb, hzc] <;> rfl, ha, hb, hc⟩

private theorem checkU32 {a : BitVec 128} (h : a.toNat < intWidthModulus .i32) :
    checkValV2 (Spec.u32 a) (.int .i32 false) = true :=
  checkVal_scalar_of_toNat_lt h

private theorem checkTriple {a b c : BitVec 128}
    (ha : checkValV2 (Spec.u32 a) (.int .i32 false) = true)
    (hb : checkValV2 (Spec.u32 b) (.int .i32 false) = true)
    (hc : checkValV2 (Spec.u32 c) (.int .i32 false) = true) :
    checkValV2 (Spec.arrayVal (a, b, c)) (.array (.int .i32 false) 3) = true := by
  change (checkValV2 (Spec.u32 a) (.int .i32 false) &&
    (checkValV2 (Spec.u32 b) (.int .i32 false) &&
      (checkValV2 (Spec.u32 c) (.int .i32 false) && true))) = true
  rw [ha, hb, hc] <;> decide

private def result (a b c : BitVec 128) : Spec.Triple :=
  match Nat.blt c.toNat b.toNat with
  | false => (a, b, c)
  | true => (a, c, b)

private theorem leOfBltFalse {a b : Nat} (h : Nat.blt b a = false) : a ≤ b := by
  apply Nat.le_of_not_lt
  intro hlt
  rw [Anneal.AiPcc.blt_true_of_lt hlt] at h
  cases h

private theorem resultCorrect (a b c : BitVec 128) :
    Spec.tailPermutation a b c (result a b c) ∧
      Spec.tailSorted (result a b c) ∧
      ((a.toNat ≤ b.toNat ∧ a.toNat ≤ c.toNat) ↔
        Spec.sorted (result a b c)) := by
  cases hCB : Nat.blt c.toNat b.toNat with
  | false =>
    simp only [result, hCB, Spec.tailSorted, Spec.sorted]
    have hbc := leOfBltFalse hCB
    refine ⟨.inl rfl, hbc, ?_⟩
    exact ⟨fun h => ⟨h.1, hbc⟩, fun h => ⟨h.1, Nat.le_trans h.1 h.2⟩⟩
  | true =>
    simp only [result, hCB, Spec.tailSorted, Spec.sorted]
    have hcb := Nat.le_of_lt (Anneal.AiPcc.lt_of_blt_true hCB)
    refine ⟨.inr rfl, hcb, ?_⟩
    exact ⟨fun h => ⟨h.2, hcb⟩, fun h => ⟨Nat.le_trans h.1 h.2, h.1⟩⟩

private theorem useU32 {tys : List MirTy} {slots : List LocalSlot}
    {mem : MemoryState} {src : Place} {v : Val} {tables : List VTableDesc}
    (hRead : readPlaceV2 tys slots mem false src =
      .ok (.int .i32 false, some v, slots, mem)) :
    evalRvalueV2 tys slots mem (.int .i32 false) (.use (.copy src)) tables =
      .ok (v, slots, mem) := by
  simp only [evalRvalueV2, evalOperandToSlotV2, hRead] <;> rfl

private theorem comparisonStep {p : Program} {body : Body} {bb : BasicBlock}
    {defId : DefId} {b i : Nat} {lid : LocalId}
    {slots slots1 slots2 slots3 : List LocalSlot}
    {cm : CallerMemory} {mem mem1 mem2 mem3 : MemoryState}
    {lhs rhs : Operand} {lv rv : Val} {answer : Bool}
    (hBody : Trusted.MirSemantics.getElem? p.bodies defId = some body)
    (hBB : Trusted.MirSemantics.getElem? body.basicBlocks b = some bb)
    (hStmt : Trusted.MirSemantics.getElem? bb.statements i =
      some (.assign ⟨lid, []⟩ (.binaryOp .lt lhs rhs)))
    (hTy : placeStaticTyV2 body.locals ⟨lid, []⟩ = some .bool)
    (hLt : evalBinOp .lt lv rv = .ok (.bool answer))
    (hL : evalPrimitiveOperandV2 body.locals slots mem lhs =
      .ok (lv, slots1, mem1))
    (hR : evalPrimitiveOperandV2 body.locals slots1 mem1 rhs =
      .ok (rv, slots2, mem2))
    (hWrite : writePlaceDestV2 slots2 mem2 (.local lid) .bool (.bool answer) =
      .ok (slots3, mem3)) :
    evalStepV2 p (stateV2 (frameV2 defId b i slots) cm mem) =
      .step (stateV2 (frameV2 defId b (i + 1) slots3) cm mem3) := by
  have hRv : evalRvalueV2 body.locals slots mem .bool (.binaryOp .lt lhs rhs)
      body.vtables = .ok (.bool answer, slots2, mem2) := by
    change evalBinaryOpNonOffsetV2 body.locals slots mem .bool .lt lhs rhs = _
    simp only [evalBinaryOpNonOffsetV2, hL, hR, hLt]
  exact evalStepV2_assign_local hBody hBB hStmt hTy hRv hWrite

private noncomputable def entry := entryProgForBody Captured.program 0

private noncomputable def start (cm : CallerMemory) (a b c : BitVec 128) :=
  stateV2 (frameV2 0 0 0
    (initLocalsLoop Captured.body_0 [Spec.arrayVal (a, b, c)] 0
      Captured.body_0.locals)) cm (entryMemoryWithCaller cm)

set_option maxHeartbeats 1000000 in
private theorem execution (cm : CallerMemory) (validMem : validCallerMemory cm = true)
    (a b c : BitVec 128) (ha : a.toNat < intWidthModulus .i32)
    (hb : b.toNat < intWidthModulus .i32) (hc : c.toNat < intWidthModulus .i32) :
    RunsV2 entry (fun out => out = Spec.returnedTriple cm (result a b c))
      (start cm a b c) := by
  have av := checkU32 ha
  have bv := checkU32 hb
  have cv := checkU32 hc
  have abc := checkTriple av bv cv
  have acb := checkTriple av cv bv
  cases hCB : Nat.blt c.toNat b.toNat
  all_goals
    simp only [result, hCB]
    have opCB := Anneal.AiPcc.evalBinOp_uint_lt (w := .i32)
      (b1 := c) (b2 := b) hc hb
    rw [hCB] at opCB
    -- Match the captured comparison statement before reducing its operands.
    repeat (first
      | refine runsV2_step (by
          refine comparisonStep (body := Captured.body_0)
            rfl ?_ ?_ ?_ opCB ?_ ?_ ?_
          · rfl
          · rfl
          · rfl
          · rfl
          · rfl
          · rfl) ?_
      | refine runsV2_step (by rfl) ?_
      | refine runsV2_step (by
          exact ArrayStep.assign (body := Captured.body_0)
            rfl rfl rfl rfl rfl
            (by first
              | rfl
              | exact useU32 (ArrayStep.readCell rfl rfl
                  (ArrayStep.indexProjection rfl) (.inr ⟨_, rfl⟩) rfl rfl rfl)
              | exact useU32 (ArrayStep.readCell rfl rfl rfl (.inl rfl) rfl rfl rfl))
            (by first
              | exact ArrayStep.writeCell cv rfl rfl rfl rfl rfl rfl
              | exact ArrayStep.writeCell bv rfl rfl rfl rfl rfl rfl
              | exact writePlaceDestV2_immediate_ok abc rfl rfl
              | exact writePlaceDestV2_immediate_ok acb rfl rfl
              | exact writePlaceDestV2_immediate_ok bv rfl rfl
              | exact writePlaceDestV2_immediate_ok cv rfl rfl
              | rfl)
            rfl) ?_)
    exact runsV2_done (evalStepV2_return_entry_ok
      validMem rfl rfl rfl rfl rfl rfl rfl rfl rfl rfl rfl) rfl

private theorem checked (q : Query) (valid : ValidEntryArgsV2 Captured.body_0 q) :
    WellFormedV2 entry q ∧ Spec.specifiesQuery Captured.program q := by
  let ⟨a, b, c, hArgs, ha, hb, hc⟩ := argsMatch valid
  have initial : initStateV2 entry q = .ok (start q.callerMem a b c) := by
    have h := BodyCtx.initStateV2_ok_frameV2
      ⟨Captured.program, 0, Captured.body_0⟩ rfl admitted valid
    rw [hArgs] at h
    exact h
  let ⟨_, hExec⟩ := execProgV2_of_runsV2 initial
    (execution q.callerMem valid.1 a b c ha hb hc)
  let ⟨safe, returns, terminates, post⟩ := spec_and_behaviorV2_of_exec_eq hExec
  let ⟨perm, orderedTail, ordered⟩ := resultCorrect a b c
  exact ⟨safe, a, b, c, result a b c, hArgs, perm, orderedTail, ordered,
    returns, terminates, post _ rfl⟩

public theorem verify : Expected.claim := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, ?_, ?_⟩
  · intro id body found
    cases id with
    | zero =>
      have same : Captured.program.bodies[0] = body := Option.some.inj found
      subst body
      refine ⟨found, admitted, ?_⟩
      intro q valid _
      exact (checked q valid).1
    | succ id => cases found
  · intro q valid
    exact (checked q valid).2

end Proof
