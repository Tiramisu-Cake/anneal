// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 02: references and raw pointers in one body.
//!
//! SmallSort: every helper takes `&mut [T]`, builds raw pointers with
//! `as_mut_ptr`, reads through `&*p` for `is_less`, and rebuilds slices with
//! `slice::from_raw_parts{,_mut}` (`sort4_stable`, `insert_tail`,
//! `small_sort_network`).
//!
//! Reading the code at 30f745e: Profile v2 refuses a body whose locals mix
//! references and raw pointers; `--experimental-tree-borrows` (Profile v3)
//! admits the mix.
//!
//! Cases (see probe.sh):
//! - `mixed-v2`: `rotate_left_1` with default flags;
//! - `mixed-tb` (main): `rotate_left_1` under `--experimental-tree-borrows`;
//! - `control`: `rotate_left_1_raw`, the same loop on raw pointers only.

pub fn rotate_left_1(v: &mut [u64]) {
    let len = v.len();
    if len < 2 {
        return;
    }
    let base = v.as_mut_ptr();
    // SAFETY: base is valid for len elements, read once and written back.
    unsafe {
        let first = base.read();
        let mut i = 1usize;
        while i < len {
            let cur: &u64 = &*base.add(i);
            base.add(i - 1).write(*cur);
            i += 1;
        }
        base.add(len - 1).write(first);
    }
}

/// Control: no references in the body.
///
/// # Safety
/// `base` is valid for reads and writes of `len` elements.
pub unsafe fn rotate_left_1_raw(base: *mut u64, len: usize) {
    if len < 2 {
        return;
    }
    // SAFETY: base is valid for len elements, read once and written back.
    unsafe {
        let first = base.read();
        let mut i = 1usize;
        while i < len {
            let cur = base.add(i).read();
            base.add(i - 1).write(cur);
            i += 1;
        }
        base.add(len - 1).write(first);
    }
}
