#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.
# Probe t1-1017: `core::cmp::max` on a derived-`Ord` fieldless enum, from the
# bundled scalar scaffold (`cargo anneal skill --example`) with `lib.rs`
# replaced. The scaffold proof does not fit these functions, so a captured
# body fails later, in a Lean phase. Exit code: the `issue` case.
source ../t1-lib.sh
work="$(t1_workdir lib.rs control.rs request*.json \
  "$T1_SCAFFOLD/Spec.lean" "$T1_SCAFFOLD/Proof.lean")"
cd "$work" || exit 2
t1_verify control-u8 request-control-u8.json
t1_verify control-match request-control-match.json
t1_verify side-eq request-side-eq.json
t1_verify issue request.json
t1_finish issue
