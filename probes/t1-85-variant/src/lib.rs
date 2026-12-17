// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

// Verbatim example from the issue.

#![no_std]

pub enum State {
    A,
    B,
}

/// Fails MIR capture with `unsupported rvalue aggregate: State::A`.
pub fn direct_variant_literal() -> State {
    State::A
}

const STATE_A: State = State::A;

/// Captures cleanly in Profile v1 because rustc emits Operand::Constant.
pub fn workaround_via_const() -> State {
    STATE_A
}
