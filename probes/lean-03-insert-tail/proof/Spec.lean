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

abbrev Triple := BitVec 128 × BitVec 128 × BitVec 128

def u32 (bits : BitVec 128) : Val := .scalar ⟨.i32, false, bits⟩

def arrayVal (xs : Triple) : Val :=
  .array [u32 xs.1, u32 xs.2.1, u32 xs.2.2]

def returnedTriple (cm : CallerMemory) (xs : Triple) : TerminalOut :=
  .returned ⟨arrayVal xs, cm⟩

def tailPermutation (a b c : BitVec 128) (out : Triple) : Prop :=
  out = (a, b, c) ∨ out = (a, c, b)

def sorted (xs : Triple) : Prop :=
  xs.1.toNat ≤ xs.2.1.toNat ∧ xs.2.1.toNat ≤ xs.2.2.toNat

def tailSorted (xs : Triple) : Prop := xs.2.1.toNat ≤ xs.2.2.toNat

noncomputable def specifiesQuery (p : Program) (q : Query) : Prop :=
  let entry := entryProgForBody p 0
  ∃ a b c : BitVec 128, ∃ xs : Triple,
    q.args = [arrayVal (a, b, c)] ∧
    tailPermutation a b c xs ∧
    tailSorted xs ∧
    ((a.toNat ≤ b.toNat ∧ a.toNat ≤ c.toNat) ↔ sorted xs) ∧
    BehaviorV2 entry q (returnedTriple q.callerMem xs) ∧
    (¬ DivergesV2 entry q) ∧
    SatisfiesPostV2 entry q (fun out => out = returnedTriple q.callerMem xs)

noncomputable def specs : SpecsV2 where
  property := fun p =>
    match Trusted.MirSemantics.getElem? p.bodies 0 with
    | none => False
    | some body => ∀ q, ValidEntryArgsV2 body q → specifiesQuery p q

end Spec

end
