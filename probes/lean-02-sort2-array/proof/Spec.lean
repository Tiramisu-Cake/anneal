-- Copyright 2026 The Fuchsia Authors
--
-- Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
-- <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
-- license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
-- This file may not be copied, modified, or distributed except according to
-- those terms.

module
prelude
public import Trusted.MirSemantics

@[expose] public section

namespace Spec

open Trusted.MirAst Trusted.MirSemantics

def returnedPair (cm : CallerMemory) (lo hi : Bool) : TerminalOut :=
  .returned ⟨.array [.bool lo, .bool hi], cm⟩

noncomputable def sortsInputs (p : Program) (q : Query) (a b : Bool) : Prop :=
  let entry := entryProgForBody p 0
  ∃ lo hi : Bool,
    (lo = true → hi = true) ∧
    ((lo = a ∧ hi = b) ∨ (lo = b ∧ hi = a)) ∧
    BehaviorV2 entry q (returnedPair q.callerMem lo hi) ∧
    (¬ DivergesV2 entry q) ∧
    SatisfiesPostV2 entry q (fun out => out = returnedPair q.callerMem lo hi)

noncomputable def specifiesQuery (p : Program) (q : Query) : Prop :=
  ∃ a b : Bool, q.args = [.bool a, .bool b] ∧ sortsInputs p q a b

noncomputable def specs : SpecsV2 where
  property := fun p =>
    match Trusted.MirSemantics.getElem? p.bodies 0 with
    | none => False
    | some body => ∀ q, ValidEntryArgsV2 body q → specifiesQuery p q

end Spec

end
