// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 09b: the SmallSort marker-trait shape of specialization.
//!
//! SmallSort (library/core/src/slice/sort/shared/smallsort.rs) declares
//! `#[unsafe(rustc_allow_lifetime_dependent_specialization)] trait
//! CopyMarker {}` with `impl<T: Copy> CopyMarker for T {}` and specializes
//! `impl<T: FreezeMarker + CopyMarker> UnstableSmallSortFreezeTypeImpl for T`.
//! The attribute needs `rustc_attrs`, a compiler-internal feature.
//!
//! Cases (see probe.sh):
//! - `allow-min-spec`: `--allow-unstable-feature min_specialization` only;
//! - `allow-both` (main): also names `rustc_attrs`.

#![feature(min_specialization, rustc_attrs)]

pub trait Threshold {
    fn threshold() -> usize;
}

#[unsafe(rustc_allow_lifetime_dependent_specialization)]
pub trait CopyMarker {}

impl<T: Copy> CopyMarker for T {}

impl<T> Threshold for T {
    default fn threshold() -> usize {
        16
    }
}

impl<T: CopyMarker> Threshold for T {
    fn threshold() -> usize {
        32
    }
}

pub fn threshold_u64() -> usize {
    <u64 as Threshold>::threshold()
}
