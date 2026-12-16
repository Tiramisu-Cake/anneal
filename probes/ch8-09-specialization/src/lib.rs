// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 09: choosing an implementation by specializing on a marker trait.
//!
//! SmallSort: `impl<T> StableSmallSortTypeImpl for T { default fn .. }` plus
//! `impl<T: FreezeMarker> ..`; the markers carry
//! `#[unsafe(rustc_allow_lifetime_dependent_specialization)]`.
//!
//! Reading the code at 30f745e: a normal crate admits an unstable feature
//! only with `--allow-unstable-feature <NAME>` (tainting the receipt), and
//! compiler-internal features stay refused
//! (trusted/rustc-capture/src/capture/driver.rs). Whether
//! `min_specialization` counts as internal, and how `default fn` resolves,
//! was not clear from the code. This crate leaves out the `rustc_*`
//! attribute to isolate `min_specialization` + `default fn`; probe 09b adds
//! the SmallSort marker-trait shape.
//!
//! Cases (see probe.sh):
//! - `no-flag`: default flags;
//! - `allow-flag` (main): `--allow-unstable-feature min_specialization`.
//!
//! The control without specialization is probe
//! `ch8-09c-specialization-control`.

#![feature(min_specialization)]

pub trait Threshold {
    fn threshold() -> usize;
}

impl<T> Threshold for T {
    default fn threshold() -> usize {
        16
    }
}

// Run 1 used `impl<T: Copy>`; rustc refuses that under `min_specialization`
// ("cannot specialize on trait `Copy`"). A concrete type is always
// applicable.
impl Threshold for u64 {
    fn threshold() -> usize {
        32
    }
}

pub fn threshold_u64() -> usize {
    <u64 as Threshold>::threshold()
}
