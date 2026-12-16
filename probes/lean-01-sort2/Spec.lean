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

def query (a b : Bool) : Query :=
  { args := [.bool a, .bool b] }

/-- The first result occupies bit 1 and the second result occupies bit 0. -/
def packed (lo hi : Bool) : TerminalOut :=
  let code := (if lo then 2 else 0) + (if hi then 1 else 0)
  .returned ⟨.scalar ⟨.i8, false, BitVec.ofNat 128 code⟩, ⟨[]⟩⟩

noncomputable def sortsInputs (p : Program) (a b : Bool) : Prop :=
  let entry := entryProgForBody p 0
  ∃ lo hi : Bool,
    (lo = true → hi = true) ∧
    ((lo = a ∧ hi = b) ∨ (lo = b ∧ hi = a)) ∧
    Behavior entry (query a b) (packed lo hi) ∧
    (¬ Diverges entry (query a b)) ∧
    SatisfiesPost entry (query a b) (fun out => out = packed lo hi)

noncomputable def specs : Specs :=
  { property := fun p => ∀ a b : Bool, sortsInputs p a b }

end Spec

end
