// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 10: `if const { size_of::<T>() <= N }` and a stack array sized by a
//! const item.
//!
//! SmallSort: `if const { size_of::<T>() <= 16 } && len >= 16`;
//! `size_of::<T>() * SCRATCH_LEN <= MAX_STACK_ARRAY_SIZE`;
//! `[T; SMALL_SORT_GENERAL_SCRATCH_LEN]`.
//!
//! Reading the code at 30f745e: `size_of` is a modeled core call and fixed
//! arrays of plain data are Profile v2; whether a body-level inline
//! `const { .. }` block in a monomorphized instance is admitted was not
//! clear (docs/alpha.md refuses `InlineConst` owners in whole-crate scope).
//!
//! Cases (see probe.sh):
//! - `plain-if` (control): `pick_plain_both`, the same test without
//!   `const { .. }`;
//! - `inline-const` (main): `pick_both`, the SmallSort shape.

const SCRATCH: usize = 8;

pub fn pick<T: Copy>(v: &[T; SCRATCH]) -> usize {
    if const { size_of::<T>() <= 16 } {
        let buf: [T; SCRATCH] = *v;
        buf.len()
    } else {
        0
    }
}

pub fn pick_both(a: &[u64; SCRATCH], b: &[[u8; 17]; SCRATCH]) -> usize {
    pick(a) + pick(b)
}

/// Control: a runtime `if` on the same condition.
pub fn pick_plain<T: Copy>(v: &[T; SCRATCH]) -> usize {
    if size_of::<T>() <= 16 {
        let buf: [T; SCRATCH] = *v;
        buf.len()
    } else {
        0
    }
}

pub fn pick_plain_both(a: &[u64; SCRATCH], b: &[[u8; 17]; SCRATCH]) -> usize {
    pick_plain(a) + pick_plain(b)
}
