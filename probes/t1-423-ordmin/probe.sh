#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe t1-423: `<usize as Ord>::min`. Exit code: the `issue` case.
source ../t1-lib.sh
work="$(t1_workdir lib.rs control.rs)"
cd "$work" || exit 2
t1_capture control-free "$PWD/control-free" --source-root "$PWD" \
  --crate-root "$PWD/control.rs" --crate-name ord_min_control --edition 2024 \
  --target x86_64-unknown-linux-gnu --select minimum_free \
  --source-file "$PWD/control.rs"
t1_capture control-method "$PWD/control-method" --source-root "$PWD" \
  --crate-root "$PWD/control.rs" --crate-name ord_min_control --edition 2024 \
  --target x86_64-unknown-linux-gnu --select minimum_method \
  --source-file "$PWD/control.rs"
t1_capture issue "$PWD/ord-min-capture" --source-root "$PWD" \
  --crate-root "$PWD/lib.rs" --crate-name ord_min_repro --edition 2024 \
  --target x86_64-unknown-linux-gnu --select minimum \
  --source-file "$PWD/lib.rs"
t1_finish issue
