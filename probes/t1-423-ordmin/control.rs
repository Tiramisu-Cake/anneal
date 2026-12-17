// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

// Controls: the free `core::cmp::min` the issue cites as already lowered, and
// the method-call spelling of the same `Ord::min`.

pub fn minimum_free(a: usize, b: usize) -> usize {
    core::cmp::min(a, b)
}

pub fn minimum_method(a: usize, b: usize) -> usize {
    a.min(b)
}
