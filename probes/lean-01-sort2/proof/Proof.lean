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
import Anneal.MirWp

namespace Proof

open Trusted.MirAst Trusted.MirSemantics Anneal.MirWp

private theorem argsMatch {args : List Val}
    (valid : ValidEntryArgs Captured.body_0 args) :
    ∃ a b : Bool, args = (Spec.query a b).args := by
  change checkArgsMatch args [.bool, .bool] = true at valid
  rw [checkArgsMatch_cons_iff] at valid
  let ⟨x, xs, hArgs, hX, hXs⟩ := valid
  rw [checkArgsMatch_cons_iff] at hXs
  let ⟨y, ys, hCons, hY, hYs⟩ := hXs
  rw [checkArgsMatch_nil_iff] at hYs
  let ⟨a, hx⟩ := checkVal_bool_iff.mp hX
  let ⟨b, hy⟩ := checkVal_bool_iff.mp hY
  refine ⟨a, b, ?_⟩
  change args = [.bool a, .bool b]
  rw [hArgs, hCons, hYs, hx, hy]

private theorem verifiedCase {a b : Bool} (lo hi : Bool)
    (ordered : lo = true → hi = true)
    (perm : (lo = a ∧ hi = b) ∨ (lo = b ∧ hi = a))
    (exec : execProg (entryProgForBody Captured.program 0) 32 (Spec.query a b)
      (fun out => out = Spec.packed lo hi)) :
    WellFormed (entryProgForBody Captured.program 0) (Spec.query a b) ∧
      Spec.sortsInputs Captured.program a b := by
  let ⟨safe, returns, terminates, post⟩ :=
    spec_and_behavior_of_wp_eq (wpProg_of_execProg exec)
  exact ⟨safe, lo, hi, ordered, perm, returns, terminates, post _ rfl⟩

private theorem checked (a b : Bool) :
    WellFormed (entryProgForBody Captured.program 0) (Spec.query a b) ∧
      Spec.sortsInputs Captured.program a b := by
  cases a <;> cases b
  · exact verifiedCase false false (by decide) (.inl ⟨rfl, rfl⟩) rfl
  · exact verifiedCase false true (by decide) (.inl ⟨rfl, rfl⟩) rfl
  · exact verifiedCase false true (by decide) (.inr ⟨rfl, rfl⟩) rfl
  · exact verifiedCase true true (by decide) (.inl ⟨rfl, rfl⟩) rfl

public theorem verify : Expected.claim := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, ?_, ?_⟩
  · intro id body found
    cases id with
    | zero =>
      have same : Captured.program.bodies[0] = body := Option.some.inj found
      subst body
      refine ⟨found, rfl, ?_⟩
      intro args valid _
      let ⟨a, b, hArgs⟩ := argsMatch valid
      rw [hArgs]
      exact (checked a b).1
    | succ id => cases found
  · exact fun a b => (checked a b).2

end Proof
