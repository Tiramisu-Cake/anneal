// Copyright 2026 The Fuchsia Authors
//
// Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
// <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
// license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
// This file may not be copied, modified, or distributed except according to
// those terms.

//! Probe 08: an `FnMut` comparator closure passed down by `&mut F`.
//!
//! SmallSort: `is_less: &mut F, F: FnMut(&T, &T) -> bool` is threaded through
//! every helper; the closure itself is built by generic callers such as
//! `<[T]>::sort` (`T::lt`), outside SmallSort.
//!
//! Reading the code at 30f745e: static non-escaping closures lower to direct
//! calls, also through monomorphized crate-local generic functions; a
//! closure defined inside a generic function is refused
//! (trusted/rustc-capture/src/extract/closures.rs).
//!
//! Cases (see probe.sh):
//! - `closure-nongeneric` (control): `sort_u64`, the closure is built in a
//!   non-generic function;
//! - `closure-in-generic` (main): `sort_by_lt::<u64>`, the closure is built
//!   inside a generic function, as in `<[T]>::sort`.

pub fn sort2<T, F: FnMut(&T, &T) -> bool>(v: &mut [T; 2], is_less: &mut F) {
    if is_less(&v[1], &v[0]) {
        let [x, y] = v;
        core::mem::swap(x, y);
    }
}

pub fn sort_by_lt<T: PartialOrd>(v: &mut [T; 2]) {
    sort2(v, &mut |a: &T, b: &T| *a < *b);
}

pub fn sort_u64(v: &mut [u64; 2]) {
    sort2(v, &mut |a: &u64, b: &u64| *a < *b);
}
