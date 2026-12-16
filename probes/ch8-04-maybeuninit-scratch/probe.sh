#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 04: MaybeUninit scratch. Exit code: `uninit-tb`.
source ../ch8-lib.sh
ch8_case uninit-raw-v2 Cargo.toml "$CH8_STUBS/v2" --select sum_raw_via_uninit
ch8_case array-raw-v2 Cargo.toml "$CH8_STUBS/v2" --select sum_raw_via_array
ch8_case array-tb Cargo.toml "$CH8_STUBS/v2" --select sum_via_array \
  --experimental-tree-borrows
ch8_case uninit-tb Cargo.toml "$CH8_STUBS/v2" --select sum_via_scratch \
  --experimental-tree-borrows
ch8_finish uninit-tb
