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
import Anneal.MirWp.V2StepShield

namespace Proof

open Trusted.MirAst Trusted.MirSemantics Anneal.MirWp

private theorem admitted :
    BodyStaticAdmittedV2 Captured.program Captured.body_0 = true := by decide

private theorem argsMatch {q : Query}
    (valid : ValidEntryArgsV2 Captured.body_0 q) :
    ∃ a b : Bool, q.args = [.bool a, .bool b] := by
  have matching := valid.2.1
  change checkArgsMatchV2 q.args [.bool, .bool] = true at matching
  rw [checkArgsMatchV2_cons_iff] at matching
  let ⟨x, xs, hArgs, hX, hXs⟩ := matching
  rw [checkArgsMatchV2_cons_iff] at hXs
  let ⟨y, ys, hCons, hY, hYs⟩ := hXs
  rw [checkArgsMatchV2_nil_iff] at hYs
  let ⟨a, hx⟩ := checkValV2_bool_iff.mp hX
  let ⟨b, hy⟩ := checkValV2_bool_iff.mp hY
  exact ⟨a, b, by rw [hArgs, hCons, hYs, hx, hy]⟩

private theorem orderedPermutation (a b : Bool) :
    ((a && b) = true → (a || b) = true) ∧
    (((a && b) = a ∧ (a || b) = b) ∨ ((a && b) = b ∧ (a || b) = a)) := by
  cases a <;> cases b <;> decide

private theorem checked (q : Query) (valid : ValidEntryArgsV2 Captured.body_0 q) :
    WellFormedV2 (entryProgForBody Captured.program 0) q ∧
      Spec.specifiesQuery Captured.program q := by
  let ⟨a, b, hArgs⟩ := argsMatch valid
  let entry := entryProgForBody Captured.program 0
  let locals := initLocalsLoop Captured.body_0 [.bool a, .bool b] 0
    Captured.body_0.locals
  let start := stateV2 (frameV2 0 0 0 locals)
    q.callerMem (entryMemoryWithCaller q.callerMem)
  let out := Spec.returnedPair q.callerMem (a && b) (a || b)
  have initial : initStateV2 entry q = .ok start := by
    have h := BodyCtx.initStateV2_ok_frameV2
      ⟨Captured.program, 0, Captured.body_0⟩ rfl admitted valid
    rw [hArgs] at h
    exact h
  have execution : RunsV2 entry (fun result => result = out) start := by
    -- Reduce the local steps, leaving the caller's memory symbolic.
    repeat (apply runsV2_step (by rfl))
    exact runsV2_done (evalStepV2_return_entry_ok
      (retVal := .array [.bool (a && b), .bool (a || b)])
      valid.1 rfl rfl rfl rfl rfl rfl rfl rfl rfl rfl rfl) rfl
  let ⟨_, hExec⟩ := execProgV2_of_runsV2 initial execution
  let ⟨safe, returns, terminates, post⟩ := spec_and_behaviorV2_of_exec_eq hExec
  let ⟨ordered, perm⟩ := orderedPermutation a b
  exact ⟨safe, a, b, hArgs, a && b, a || b, ordered, perm, returns, terminates,
    post _ rfl⟩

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
