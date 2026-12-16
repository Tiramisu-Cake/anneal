// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 07: one generic helper; what claim can be made about every `T`.
//!
//! SmallSort: every function is generic over `T` and `F`, and Challenge 8
//! asks for all slices over a generic `T`.
//!
//! Reading the code at 30f745e: only concrete instances are captured, via a
//! monomorphic caller or `instantiations` / `--instantiate` (docs/alpha.md);
//! generic "family" capture exists only as untrusted theory input.
//!
//! Cases (see probe.sh):
//! - `via-root` (control): `use_both`, a monomorphic root that calls
//!   `swap_lt::<u64>` and `swap_lt::<[u8; 17]>`;
//! - `explicit`: `--instantiate` both instances, no root;
//! - `generic-root` (main): `--select swap_lt`, the generic item itself as a
//!   root, i.e. the closest thing to "for every `T`".
//!
//! `key` is a fn pointer so that the probe does not depend on closures
//! (probe 08).

pub fn swap_lt<T: Copy>(v: &mut [T; 2], key: fn(&T) -> u64) {
    if key(&v[1]) < key(&v[0]) {
        let t = v[0];
        v[0] = v[1];
        v[1] = t;
    }
}

fn key_u64(x: &u64) -> u64 {
    *x
}

fn key_arr(x: &[u8; 17]) -> u64 {
    x[0] as u64
}

pub fn use_both(a: &mut [u64; 2], b: &mut [[u8; 17]; 2]) {
    swap_lt(a, key_u64);
    swap_lt(b, key_arr);
}
