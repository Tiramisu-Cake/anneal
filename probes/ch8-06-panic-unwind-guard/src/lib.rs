// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 06: panic safety, a panic in the middle of a guarded element move.
//!
//! SmallSort: `insert_tail` reads `tail` into a `ManuallyDrop` temporary and
//! lets a `CopyOnDrop` guard write it back on every exit, including unwinding
//! out of `is_less`. The theorem we want: under `--panic unwind`, if
//! `is_less` panics, there is no UB and the slice holds a permutation of its
//! input. Here a plain `panic!` stands in for a panicking comparator.
//!
//! Reading the code at 30f745e: under `--panic unwind`, capture keeps live
//! cleanup edges (trusted/rustc-capture/src/extract/drops.rs), the semantics
//! end in `.unwound`, and a spec states `SafeContractV2.postUnwind`.
//!
//! Cases (see probe.sh, all with `--panic unwind`):
//! - `scalar-guard-unwind`: `count_then_panic`, a guard without pointers
//!   whose `Drop` runs on the unwind path (Profile v2, reaches Lean);
//! - `guard-tb-nopanic` (control): `shift_no_panic`, the guard without the
//!   panic;
//! - `guard-tb-unwind` (main): `shift_into_place`, the SmallSort shape.

use core::mem::ManuallyDrop;

struct Hole {
    src: *const u64,
    dst: *mut u64,
}

impl Drop for Hole {
    fn drop(&mut self) {
        // SAFETY: src points to the saved value, dst to the open slot.
        unsafe { core::ptr::copy_nonoverlapping(self.src, self.dst, 1) };
    }
}

pub fn shift_into_place(v: &mut [u64; 2]) {
    let base = v.as_mut_ptr();
    // SAFETY: indices 0 and 1 are in bounds.
    unsafe {
        let tmp = ManuallyDrop::new(base.add(1).read());
        let mut hole = Hole { src: &*tmp, dst: base.add(1) };
        if *tmp == u64::MAX {
            panic!("comparator panicked"); // the guard restores v[1]
        }
        if *tmp < *base {
            core::ptr::copy_nonoverlapping(base, base.add(1), 1);
            hole.dst = base;
        }
    } // hole drops: tmp lands in the open slot on both return and unwind
}

/// Control: the same guarded move without a panic.
pub fn shift_no_panic(v: &mut [u64; 2]) {
    let base = v.as_mut_ptr();
    // SAFETY: indices 0 and 1 are in bounds.
    unsafe {
        let tmp = ManuallyDrop::new(base.add(1).read());
        let mut hole = Hole { src: &*tmp, dst: base.add(1) };
        if *tmp < *base {
            core::ptr::copy_nonoverlapping(base, base.add(1), 1);
            hole.dst = base;
        }
    }
}

struct Restore {
    saved: u64,
}

impl Drop for Restore {
    fn drop(&mut self) {
        self.saved = self.saved.wrapping_add(1);
    }
}

/// A pointer-free guard on the unwind path.
pub fn count_then_panic(x: u64) -> u64 {
    let guard = Restore { saved: x };
    if x == u64::MAX {
        panic!("comparator panicked");
    }
    guard.saved
}
