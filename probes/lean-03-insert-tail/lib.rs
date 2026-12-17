// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

/// Performs the first insertion step by ordering the final two elements.
///
/// The first element stays in place. The entire result is ascending
/// exactly when the first element was no larger than either tail element.
pub fn insert_tail(mut xs: [u32; 3]) -> [u32; 3] {
    let left = 1;
    let right = 2;
    if xs[right] < xs[left] {
        let tmp = xs[left];
        xs[left] = xs[right];
        xs[right] = tmp;
    }
    xs
}
