// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 13 (run 2): gap-map rows that run 1 did not probe.
//!
//! SmallSort (library/core/src/slice/sort/shared/smallsort.rs):
//! - `for offset in [0, len_div_2]`, `for i in a..b` and
//!   `for _ in 0..len_div_2` in `small_sort_general_with_scratch` and
//!   `bidirectional_merge`;
//! - `merge_up` / `merge_down` return `(*const T, *const T, *mut T)`, and
//!   `bidirectional_merge` destructures it;
//! - `slice::from_raw_parts_mut` on a pointer from `as_mut_ptr`, in a body
//!   that also holds references.
//!
//! Cases (see probe.sh):
//! - `while-index` (control): `sum_while`, a counted `while` loop;
//! - `for-range`: `sum_range`, `for i in 0..n`;
//! - `for-array`: `sum_offsets`, `for off in [0, n / 2]`;
//! - `ptr-tuple`: `advance_both`, raw pointers only, a callee returns a
//!   tuple of raw pointers that the caller destructures;
//! - `from-raw-parts-tb`: `tail_sum` under `--experimental-tree-borrows`.

pub fn sum_while(n: usize) -> usize {
    let mut acc = 0usize;
    let mut i = 0usize;
    while i < n {
        acc = acc.wrapping_add(i);
        i += 1;
    }
    acc
}

pub fn sum_range(n: usize) -> usize {
    let mut acc = 0usize;
    for i in 0..n {
        acc = acc.wrapping_add(i);
    }
    acc
}

pub fn sum_offsets(n: usize) -> usize {
    let mut acc = 0usize;
    for off in [0, n / 2] {
        acc = acc.wrapping_add(off);
    }
    acc
}

/// # Safety
/// `a`, `b` and `out` may be advanced by one element.
unsafe fn step(
    a: *const u64,
    b: *const u64,
    out: *mut u64,
    take_a: bool,
) -> (*const u64, *const u64, *mut u64) {
    // SAFETY: see the function contract.
    unsafe {
        let a = a.add(take_a as usize);
        let b = b.add(!take_a as usize);
        (a, b, out.add(1))
    }
}

/// # Safety
/// `a`, `b` and `out` may be advanced by one element.
pub unsafe fn advance_both(
    a: *const u64,
    b: *const u64,
    out: *mut u64,
) -> *mut u64 {
    // SAFETY: see the function contract.
    let (_a, _b, out) = unsafe { step(a, b, out, true) };
    out
}

pub fn tail_sum(v: &mut [u64]) -> u64 {
    let len = v.len();
    if len < 2 {
        return 0;
    }
    let base = v.as_mut_ptr();
    // SAFETY: base.add(1) .. base.add(len) lies inside v.
    let tail = unsafe { core::slice::from_raw_parts_mut(base.add(1), len - 1) };
    tail[0].wrapping_add(tail[len - 2])
}
