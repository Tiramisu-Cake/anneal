// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 04: uninitialized stack scratch through `MaybeUninit`.
//!
//! SmallSort: `small_sort_general` and `small_sort_network` allocate
//! `MaybeUninit::<[T; N]>::uninit()`, cast its pointer to `*mut T`, and use it
//! as merge scratch; the stable entry point receives
//! `&mut [MaybeUninit<T>]`.
//!
//! Reading the code at 30f745e: capture lowers only crate-local non-generic
//! unions, so `MaybeUninit<_>` should be refused as an unsupported type
//! (trusted/rustc-capture/src/extract/types.rs). Open PR 1107 models
//! `MaybeUninit<T>` for pointer-free `T`.
//!
//! Cases (see probe.sh):
//! - `uninit-raw-v2`: `sum_raw_via_uninit`, raw pointers only (Profile v2);
//! - `array-raw-v2` (control): the same with an initialized array;
//! - `array-tb` (control): `sum_via_array`, `&[u64; 4]` plus raw pointers;
//! - `uninit-tb` (main): `sum_via_scratch`, the SmallSort shape.

use core::mem::MaybeUninit;

pub fn sum_via_scratch(src: &[u64; 4]) -> u64 {
    let mut scratch = MaybeUninit::<[u64; 4]>::uninit();
    let dst = scratch.as_mut_ptr() as *mut u64;
    let mut acc = 0u64;
    // SAFETY: dst is valid for 4 writes; each slot is written before it is
    // read.
    unsafe {
        let mut i = 0usize;
        while i < 4 {
            dst.add(i).write(src[i]);
            acc = acc.wrapping_add(dst.add(i).read());
            i += 1;
        }
    }
    acc
}

/// Control for `sum_via_scratch`: an initialized array instead of
/// `MaybeUninit`.
pub fn sum_via_array(src: &[u64; 4]) -> u64 {
    let mut scratch = [0u64; 4];
    let dst = scratch.as_mut_ptr();
    let mut acc = 0u64;
    // SAFETY: dst is valid for 4 reads and writes.
    unsafe {
        let mut i = 0usize;
        while i < 4 {
            dst.add(i).write(src[i]);
            acc = acc.wrapping_add(dst.add(i).read());
            i += 1;
        }
    }
    acc
}

/// `MaybeUninit` scratch with raw pointers only.
///
/// # Safety
/// `src` is valid for reads of 4 elements.
pub unsafe fn sum_raw_via_uninit(src: *const u64) -> u64 {
    let mut scratch = MaybeUninit::<[u64; 4]>::uninit();
    // `&raw mut` rather than `as_mut_ptr()`, which would add a `&mut` local.
    let dst = &raw mut scratch as *mut u64;
    let mut acc = 0u64;
    // SAFETY: see the function contract; slots are written before read.
    unsafe {
        let mut i = 0usize;
        while i < 4 {
            dst.add(i).write(src.add(i).read());
            acc = acc.wrapping_add(dst.add(i).read());
            i += 1;
        }
    }
    acc
}

/// Control for `sum_raw_via_uninit`: an initialized array.
///
/// # Safety
/// `src` is valid for reads of 4 elements.
pub unsafe fn sum_raw_via_array(src: *const u64) -> u64 {
    let mut scratch = [0u64; 4];
    let dst = &raw mut scratch as *mut u64;
    let mut acc = 0u64;
    // SAFETY: see the function contract.
    unsafe {
        let mut i = 0usize;
        while i < 4 {
            dst.add(i).write(src.add(i).read());
            acc = acc.wrapping_add(dst.add(i).read());
            i += 1;
        }
    }
    acc
}
