// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

/// Inserts the final element into an ascending two-element prefix.
///
/// The result is a permutation for every input and is ascending whenever
/// the first two input elements are ascending.
pub fn insert_tail(mut xs: [u32; 3]) -> [u32; 3] {
    let mut i = 2;
    while i > 0 {
        let j = i - 1;
        if xs[i] < xs[j] {
            let tmp = xs[j];
            xs[j] = xs[i];
            xs[i] = tmp;
            i = j;
        } else {
            break;
        }
    }
    xs
}
