#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 12: cold literal panic. Exit code: `cold-panic-unwind`.
source ../ch8-lib.sh
ch8_case no-panic Cargo.toml "$CH8_STUBS/v2" --select merge_counts_no_check \
  --panic unwind
ch8_case cold-panic-abort Cargo.toml "$CH8_STUBS/v2" --select merge_counts \
  --panic abort
ch8_case cold-panic-unwind Cargo.toml "$CH8_STUBS/v2" --select merge_counts \
  --panic unwind
ch8_finish cold-panic-unwind
