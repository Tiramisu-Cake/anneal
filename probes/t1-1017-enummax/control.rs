// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

// Controls: `core::cmp::max` on an integer, and the explicit `match` the
// issue names as the Profile v1 workaround. `is_divergent` is the issue's
// second observation (derived `PartialEq`).

#[derive(PartialEq, Eq, PartialOrd, Ord, Clone, Copy, Debug)]
pub enum Verdict {
    Ok,
    Divergent,
    Unknown,
}

pub fn worse_u8(a: u8, b: u8) -> u8 {
    core::cmp::max(a, b)
}

pub fn worse_match(a: Verdict, b: Verdict) -> Verdict {
    match (a, b) {
        (Verdict::Unknown, _) | (_, Verdict::Unknown) => Verdict::Unknown,
        (Verdict::Divergent, _) | (_, Verdict::Divergent) => Verdict::Divergent,
        _ => Verdict::Ok,
    }
}

pub fn is_divergent(v: Verdict) -> bool {
    v == Verdict::Divergent
}
