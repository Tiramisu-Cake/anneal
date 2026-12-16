#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 02: references mixed with raw pointers. Exit code: `mixed-tb`.
source ../ch8-lib.sh
ch8_case mixed-v2 Cargo.toml "$CH8_STUBS/v2" --select rotate_left_1
ch8_case control Cargo.toml "$CH8_STUBS/v2" --select rotate_left_1_raw
ch8_case mixed-tb Cargo.toml "$CH8_STUBS/v2" --select rotate_left_1 \
  --experimental-tree-borrows
ch8_finish mixed-tb
