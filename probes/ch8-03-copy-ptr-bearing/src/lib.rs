// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 03: `ptr::read` / `copy_nonoverlapping` / `write` of an element type
//! whose bytes carry pointer provenance.
//!
//! SmallSort moves whole elements of any `T` with `copy_nonoverlapping`,
//! `copy`, `read` and `write`; `T = &str` is a common instance.
//!
//! Reading the code at 30f745e: for plain data these are Profile v2 core
//! calls, while copying bytes with provenance returns `.unsupported` at
//! evaluation (trusted/lean/Trusted/MirSemantics/CoreContracts.lean). Both
//! functions below mix `&mut [_]` with raw pointers, so they need
//! `--experimental-tree-borrows`. This probe only sees capture: a difference
//! between the two cases is a capture-time refusal of `*mut &u8`.
//!
//! Cases (see probe.sh):
//! - `ptr-elem-tb` (main): `swap_first_two` over `&u8` elements;
//! - `plain-elem-tb` (control): the same over `u64`;
//! - `ptr-elem-raw-v2`: `swap_first_two_raw`, raw pointers only, Profile v2.

pub fn swap_first_two(v: &mut [&u8]) {
    if v.len() < 2 {
        return;
    }
    let base = v.as_mut_ptr();
    // SAFETY: indices 0 and 1 are in bounds and distinct.
    unsafe {
        let tmp = core::ptr::read(base);
        core::ptr::copy_nonoverlapping(base.add(1), base, 1);
        core::ptr::write(base.add(1), tmp);
    }
}

/// Control: the same moves on plain data.
pub fn swap_first_two_u64(v: &mut [u64]) {
    if v.len() < 2 {
        return;
    }
    let base = v.as_mut_ptr();
    // SAFETY: indices 0 and 1 are in bounds and distinct.
    unsafe {
        let tmp = core::ptr::read(base);
        core::ptr::copy_nonoverlapping(base.add(1), base, 1);
        core::ptr::write(base.add(1), tmp);
    }
}

/// Raw-pointer-only variant over `&u8` elements, for Profile v2 (no
/// references among the locals). The raw-only control for plain data is
/// `rotate_left_1_raw` in probe 02.
///
/// # Safety
/// `base` is valid for reads and writes of two elements.
pub unsafe fn swap_first_two_raw(base: *mut &u8) {
    // SAFETY: indices 0 and 1 are in bounds and distinct.
    unsafe {
        let tmp = core::ptr::read(base);
        core::ptr::copy_nonoverlapping(base.add(1), base, 1);
        core::ptr::write(base.add(1), tmp);
    }
}
