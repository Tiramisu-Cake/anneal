// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 12: a cold, never-inlined panic for an inconsistent comparator,
//! after a two-cursor merge.
//!
//! SmallSort: `bidirectional_merge` ends with
//! `if left != left_end || right != right_end { panic_on_ord_violation() }`;
//! `panic_on_ord_violation` is `#[inline(never)] #[cold] fn -> !` with a
//! literal `panic!`.
//!
//! Reading the code at 30f745e: `#[cold]` and `#[inline(never)]` are
//! admitted, and a literal `panic!` lowers to the core call `PanicAbort`
//! (trusted/rustc-capture/src/extract/calls.rs): `.aborted` under
//! `--panic abort`, the unwind edge under `--panic unwind`. Here the branch
//! is unreachable for `u64`; the probe checks capture only. Indices are used
//! instead of pointers to stay clear of probe 01.
//!
//! Cases (see probe.sh):
//! - `no-panic` (control): `merge_counts_no_check`, the merge without the
//!   final check;
//! - `cold-panic-abort`: `merge_counts` under `--panic abort`;
//! - `cold-panic-unwind` (main): `merge_counts` under `--panic unwind`.

#[inline(never)]
#[cold]
fn ord_violation() -> ! {
    panic!("user-provided comparison function does not correctly implement a total order");
}

pub fn merge_counts(a: &[u64; 2], b: &[u64; 2], out: &mut [u64; 4]) {
    let (mut i, mut j, mut k) = (0usize, 0usize, 0usize);
    while k < 4 {
        let take_a = j >= 2 || (i < 2 && a[i] <= b[j]);
        if take_a {
            out[k] = a[i];
            i += 1;
        } else {
            out[k] = b[j];
            j += 1;
        }
        k += 1;
    }
    if i != 2 || j != 2 {
        ord_violation();
    }
}

/// Control: the same merge without the final check.
pub fn merge_counts_no_check(a: &[u64; 2], b: &[u64; 2], out: &mut [u64; 4]) {
    let (mut i, mut j, mut k) = (0usize, 0usize, 0usize);
    while k < 4 {
        let take_a = j >= 2 || (i < 2 && a[i] <= b[j]);
        if take_a {
            out[k] = a[i];
            i += 1;
        } else {
            out[k] = b[j];
            j += 1;
        }
        k += 1;
    }
}
