-- Copyright 2026 The Fuchsia Authors
--
-- Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
-- <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
-- license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
-- This file may not be copied, modified, or distributed except according to
-- those terms.

module
prelude
public import Anneal.MirWp.V2StepShield
import Anneal.AiPcc.MirBridge

namespace ArrayStep

open Trusted.MirAst Trusted.MirSemantics Anneal.MirWp Anneal.MirTotal

public theorem indexProjection {tys : List MirTy} {slots : List LocalSlot}
    {mem : MemoryState} {idx : LocalId} {i : Nat}
    (hIndex : readIndexLocalV2 tys slots mem idx = .ok i) :
    resolveIndexProjsV2 tys slots mem [.index idx] =
      .ok [.constantIndex i (i + 1) false] := by
  simp only [resolveIndexProjsV2, hIndex, consResolvedProjV2]

public theorem readCell {tys : List MirTy} {slots : List LocalSlot}
    {mem : MemoryState} {arr : LocalId} {elem : MirTy} {len : Nat}
    {vs : List Val} {ps : List ProjectionElem} {off minLen i : Nat}
    {fromEnd : Bool} {v : Val}
    (hTy : Trusted.MirSemantics.getElem? tys arr = some (.array elem len))
    (hSlot : Trusted.MirSemantics.getElem? slots arr =
      some (.immediate (some (.array vs))))
    (hProj : resolveIndexProjsV2 tys slots mem ps =
      .ok [.constantIndex off minLen fromEnd])
    (hNonDeref : ps = [.constantIndex off minLen fromEnd] ∨
      ∃ idx : LocalId, ps = [.index idx])
    (hLen : Nat.beq vs.length len = true)
    (hOff : constantIndexOffset len off minLen fromEnd = .ok i)
    (hGet : Trusted.MirSemantics.getElem? vs i = some v) :
    readPlaceV2 tys slots mem false ⟨arr, ps⟩ =
      .ok (elem, some v, slots, mem) := by
  have hRead : projectValFieldV2 (.array elem len) (.array vs)
      [.constantIndex off minLen fromEnd] = .ok (elem, v) := by
    simp only [projectValFieldV2, projectOneElemV2, hLen, hOff, hGet,
      Bool.not_true, ite_bool_false rfl] <;> rfl
  cases hNonDeref with
  | inl h => subst ps; simp only [readPlaceV2, hTy, hSlot, hProj, hRead] <;> rfl
  | inr h =>
    let ⟨idx, heq⟩ := h
    subst ps
    simp only [readPlaceV2, hTy, hSlot, hProj, hRead] <;> rfl

public theorem writeCell {slots slots' : List LocalSlot} {mem : MemoryState}
    {arr : LocalId} {elem : MirTy} {len : Nat} {vs vs' : List Val}
    {off minLen i : Nat} {fromEnd : Bool} {old v : Val}
    (hVal : checkValV2 v elem = true)
    (hSlot : Trusted.MirSemantics.getElem? slots arr =
      some (.immediate (some (.array vs))))
    (hLen : Nat.beq vs.length len = true)
    (hOff : constantIndexOffset len off minLen fromEnd = .ok i)
    (hGet : Trusted.MirSemantics.getElem? vs i = some old)
    (hSet : Trusted.MirSemantics.setElem? vs i v = some vs')
    (hFrame : Trusted.MirSemantics.setElem? slots arr
      (.immediate (some (.array vs'))) = some slots') :
    writePlaceDestV2 slots mem (.localProj arr (.array elem len)
        [.constantIndex off minLen fromEnd]) elem v = .ok (slots', mem) := by
  have hUpdate : updateValAtProjV2 (.array elem len) (.array vs)
      [.constantIndex off minLen fromEnd] v = .ok (.array vs') := by
    simp only [updateValAtProjV2, hLen, hOff, hGet, hVal, hSet,
      Bool.not_true, ite_bool_false rfl, ite_bool_true rfl] <;> rfl
  simp only [writePlaceDestV2, hVal, hSlot, hUpdate, hFrame,
    Bool.not_true, ite_bool_false rfl] <;> rfl

public theorem otherCell {vs vs' : List Val} {i j : Nat} {v : Val}
    (hSet : Trusted.MirSemantics.setElem? vs i v = some vs') (hNe : i ≠ j) :
    Trusted.MirSemantics.getElem? vs' j = Trusted.MirSemantics.getElem? vs j := by
  rw [← compSetElem?_eq] at hSet
  exact (compGetElem?_eq vs' j).symm.trans
    ((Anneal.AiPcc.compGetElem?_setElem_ne hSet hNe).trans (compGetElem?_eq vs j))

public theorem assign {p : Program} {body : Body} {bb : BasicBlock}
    {defId : DefId} {b i : Nat} {slots slots1 slots2 : List LocalSlot}
    {cm : CallerMemory} {mem mem1 mem2 : MemoryState} {dst : Place} {rv : Rvalue}
    {ty : MirTy} {dest : PlaceDestV2} {v : Val}
    (hBody : Trusted.MirSemantics.getElem? p.bodies defId = some body)
    (hBB : Trusted.MirSemantics.getElem? body.basicBlocks b = some bb)
    (hStmt : Trusted.MirSemantics.getElem? bb.statements i = some (.assign dst rv))
    (hTy : placeStaticTyV2 body.locals dst = some ty)
    (hDest : resolvePlaceDestV2 body.locals slots mem dst ty = .ok dest)
    (hRv : evalRvalueV2 body.locals slots mem ty rv body.vtables =
      .ok (v, slots1, mem1))
    (hWrite : writePlaceDestV2 slots1 mem1 dest ty v = .ok (slots2, mem2))
    (hHaz : checkAssignCopyHazardV2 body.locals slots mem dest ty rv = .ok ()) :
    evalStepV2 p (stateV2 (frameV2 defId b i slots) cm mem) =
      .step (stateV2 (frameV2 defId b (i + 1) slots2) cm mem2) := by
  rw [evalStepV2_stmt hBody hBB hStmt]
  simp only [evalStatementV2, frameV2, hTy, hDest, hRv, hWrite, hHaz] <;> rfl

end ArrayStep
