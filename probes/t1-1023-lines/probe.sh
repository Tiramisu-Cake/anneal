#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe t1-1023: `str::lines().count()`. Exit code: the `issue` case.
source ../t1-lib.sh
work="$(t1_workdir probe.rs control.rs)"
cd "$work" || exit 2
t1_capture control-empty "$PWD/out-empty" --crate-root "$PWD/control.rs" \
  --source-root "$PWD" --source-file "$PWD/control.rs" --crate-name probe \
  --target x86_64-unknown-linux-gnu --select empty_only
t1_capture control-len "$PWD/out-len" --crate-root "$PWD/control.rs" \
  --source-root "$PWD" --source-file "$PWD/control.rs" --crate-name probe \
  --target x86_64-unknown-linux-gnu --select byte_len
t1_capture issue "$PWD/out" --crate-root "$PWD/probe.rs" \
  --source-root "$PWD" --source-file "$PWD/probe.rs" --crate-name probe \
  --target x86_64-unknown-linux-gnu --select line_count
t1_finish issue
