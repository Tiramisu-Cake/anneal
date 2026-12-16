// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 09c, control for probe 09: the same trait call without specialization.

pub trait Threshold {
    fn threshold() -> usize;
}

impl<T: Copy> Threshold for T {
    fn threshold() -> usize {
        32
    }
}

pub fn threshold_u64() -> usize {
    <u64 as Threshold>::threshold()
}
