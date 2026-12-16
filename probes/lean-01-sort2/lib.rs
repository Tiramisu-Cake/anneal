// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

/// Sorts two booleans as false < true, packing them into bits 1 and 0.
pub fn sort2(a: bool, b: bool) -> u8 {
    if a & b {
        3
    } else if a | b {
        1
    } else {
        0
    }
}
