// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 11: branchless selection and optimizer hints.
//!
//! SmallSort: `hint::select_unpredictable` on pointers; `bool as usize`
//! offsets; `intrinsics::assume`; `intrinsics::abort_immediate` on
//! impossible lengths.
//!
//! Reading the code at 30f745e: `select_unpredictable` is not a modeled core
//! call; `bool as usize` is a Profile v1 cast; `core_intrinsics` is refused
//! on normal crates, so `assume` and `abort_immediate` are not called here.
//! `core::hint::assert_unchecked` is the stable stand-in for `assume`.
//! `select_unpredictable` selects values, not pointers, to stay clear of
//! probe 02.
//!
//! Cases (see probe.sh):
//! - `bool-as-usize` (control): `index_of_min`;
//! - `if-else` (control): `min_val_if`, `min_val` written with `if`;
//! - `assert-unchecked`: `half_nonzero`;
//! - `select-unpredictable` (main): `min_val`.

pub fn min_val(a: u64, b: u64) -> u64 {
    core::hint::select_unpredictable(b < a, b, a)
}

/// Control for `min_val`.
pub fn min_val_if(a: u64, b: u64) -> u64 {
    if b < a { b } else { a }
}

pub fn index_of_min(v: &[u64; 2]) -> usize {
    let c = v[1] < v[0];
    c as usize
}

pub fn half_nonzero(len: usize) -> usize {
    if len < 2 {
        return 0;
    }
    let h = len / 2;
    // SAFETY: len >= 2.
    unsafe { core::hint::assert_unchecked(h != 0) };
    h
}
