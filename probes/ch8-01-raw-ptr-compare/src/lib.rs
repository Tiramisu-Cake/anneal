// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 01: comparing raw pointers (`==`, `!=`, `<`).
//!
//! SmallSort (verify-rust-std, library/core/src/slice/sort/shared/
//! smallsort.rs): `insert_tail` stops on `sift == begin`,
//! `insertion_sort_shift_left` loops `while tail != v_end`,
//! `bidirectional_merge` compares `left < left_end` and `left != left_end`.
//!
//! Reading the code at 30f745e: capture maps `Eq`/`Lt` without looking at the
//! operand types (trusted/rustc-capture/src/mir_shared.rs), while
//! `evalBinOp` has no case for pointer values and returns `.unsupported`
//! (trusted/lean/Trusted/MirSemantics/Ops.lean). The probe shows how far a
//! raw-pointer comparison gets: capture, Lean elaboration of the captured
//! program, or neither.
//!
//! Cases (see probe.sh):
//! - `ne-loop` (main): `distance_by_walk`, a `while p != end` loop;
//! - `lt`: `ptr_lt`, a bare `a < b`;
//! - `ne-loop-tb`: `distance_by_walk` under `--experimental-tree-borrows`;
//! - `control`: `walk_n`, the same raw-pointer walk counted by an index, with
//!   no pointer comparison;
//! - `eval-lemma`: `walk_n` again, with a proof module that also checks by
//!   `rfl` that `evalBinOp .lt` on two pointer values is `.unsupported`;
//! - `ne-addr`, `ne-cast`, `ptr-eq` (run 2): rewrites a user could try
//!   instead of `!=` on pointers: `p.addr() != end.addr()`,
//!   `p as usize != end as usize`, and `core::ptr::eq`.

/// # Safety
/// `begin..=end` lies in one allocation and `end` is reachable from `begin`.
pub unsafe fn distance_by_walk(begin: *const u64, end: *const u64) -> usize {
    let mut p = begin;
    let mut n = 0usize;
    while p != end {
        // SAFETY: p < end inside one allocation.
        p = unsafe { p.add(1) };
        n = n.wrapping_add(1);
    }
    n
}

pub fn ptr_lt(a: *const u64, b: *const u64) -> bool {
    a < b
}

/// Control: the same walk without comparing pointers.
///
/// # Safety
/// `begin.add(n)` stays inside (or one past) `begin`'s allocation.
pub unsafe fn walk_n(begin: *const u64, n: usize) -> *const u64 {
    let mut p = begin;
    let mut i = 0usize;
    while i < n {
        // SAFETY: i < n, so p stays in bounds.
        p = unsafe { p.add(1) };
        i += 1;
    }
    p
}

/// Run 2: compare addresses through `addr()`.
///
/// # Safety
/// As for `distance_by_walk`.
pub unsafe fn distance_by_addr(begin: *const u64, end: *const u64) -> usize {
    let mut p = begin;
    let mut n = 0usize;
    while p.addr() != end.addr() {
        // SAFETY: p < end inside one allocation.
        p = unsafe { p.add(1) };
        n = n.wrapping_add(1);
    }
    n
}

/// Run 2: compare addresses through `as usize` casts.
///
/// # Safety
/// As for `distance_by_walk`.
pub unsafe fn distance_by_cast(begin: *const u64, end: *const u64) -> usize {
    let mut p = begin;
    let mut n = 0usize;
    while p as usize != end as usize {
        // SAFETY: p < end inside one allocation.
        p = unsafe { p.add(1) };
        n = n.wrapping_add(1);
    }
    n
}

/// Run 2: `core::ptr::eq`.
pub fn ptr_eq(a: *const u64, b: *const u64) -> bool {
    core::ptr::eq(a, b)
}
