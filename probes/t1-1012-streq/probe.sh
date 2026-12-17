#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe t1-1012: `matches!(s, "docx")` on `&str`. Exit code: the `issue` case.
source ../t1-lib.sh
work="$(t1_workdir lib.rs control.rs)"
cd "$work" || exit 2
t1_capture control captured-control \
  --crate-root control.rs --source-file control.rs \
  --crate-name format_probe --target x86_64-unknown-linux-gnu \
  --select is_d
t1_capture issue captured \
  --crate-root lib.rs --source-file lib.rs \
  --crate-name format_probe --target x86_64-unknown-linux-gnu \
  --select is_docx
t1_finish issue
