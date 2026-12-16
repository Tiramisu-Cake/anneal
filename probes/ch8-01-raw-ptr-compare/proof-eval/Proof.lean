-- Copyright 2026 The Fuchsia Authors
--
-- Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
-- <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
-- license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
-- This file may not be copied, modified, or distributed except according to
-- those terms.

-- Probe 01, case `eval-lemma`: besides the `sorry` claim, check by `rfl`
-- that the Profile v1/v2 binary-operator evaluator has no rule for pointer
-- operands. If this module elaborates, `evalBinOp` returns `.unsupported`
-- for `<` and `==` on two pointers into the same allocation.

module
prelude
public import Expected
import Trusted.MirSemantics

namespace Proof

open Trusted.MirAst Trusted.MirSemantics

theorem ptrLtUnsupported :
    evalBinOp BinOp.lt (Val.ptr ⟨some 0, 0, .isize⟩)
      (Val.ptr ⟨some 0, 8, .isize⟩) = Except.error FaultKind.unsupported :=
  rfl

theorem ptrEqUnsupported :
    evalBinOp BinOp.eq (Val.ptr ⟨some 0, 0, .isize⟩)
      (Val.ptr ⟨some 0, 0, .isize⟩) = Except.error FaultKind.unsupported :=
  rfl

public theorem verify : Expected.claim := by
  sorry

end Proof
