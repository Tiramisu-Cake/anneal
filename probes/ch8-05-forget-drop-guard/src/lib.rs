// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 05: a raw-pointer guard with a user `Drop` impl, disarmed by
//! `mem::forget`.
//!
//! SmallSort: `CopyOnDrop { src: *const T, dst: *mut T, len }` with
//! `impl Drop`; it guards `bidirectional_merge` and is disarmed by
//! `mem::forget(drop_guard)`, while `insert_tail` lets the same guard run.
//!
//! Reading the code at 30f745e: user `Drop` impls lower to calls of the
//! crate-local `Drop::drop` (trusted/rustc-capture/src/extract/drops.rs);
//! `core::mem::forget` is not a modeled core call. The guard takes
//! `&mut CopyOnDrop`, a reference to a raw-pointer struct, so the SmallSort
//! shape needs `--experimental-tree-borrows`.
//!
//! Cases (see probe.sh):
//! - `forget-scalar`: `forget_scalar`, `mem::forget` on a `u64` only;
//! - `drop-guard-tb` (control): `move_always`, the guard always drops;
//! - `forget-guard-tb` (main): `move_or_keep`, the SmallSort shape.

struct CopyOnDrop {
    src: *const u64,
    dst: *mut u64,
}

impl Drop for CopyOnDrop {
    fn drop(&mut self) {
        // SAFETY: the guard's creator promises src/dst valid and disjoint.
        unsafe { core::ptr::copy_nonoverlapping(self.src, self.dst, 1) };
    }
}

pub fn move_or_keep(src: &u64, dst: &mut u64, keep: bool) {
    let guard = CopyOnDrop { src, dst };
    if keep {
        core::mem::forget(guard); // disarm: dst keeps its old value
    } // else: guard drops here and copies src into dst
}

/// Control: the same guard, never forgotten.
pub fn move_always(src: &u64, dst: &mut u64) {
    let _guard = CopyOnDrop { src, dst };
}

/// `mem::forget` alone, on a type without drop glue.
pub fn forget_scalar(x: u64) -> u64 {
    core::mem::forget(x);
    x
}
