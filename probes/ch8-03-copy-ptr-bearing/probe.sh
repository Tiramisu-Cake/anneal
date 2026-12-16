#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 03: copies of pointer-bearing elements. Exit code: `ptr-elem-tb`.
source ../ch8-lib.sh
ch8_case plain-elem-tb Cargo.toml "$CH8_STUBS/v2" \
  --select swap_first_two_u64 --experimental-tree-borrows
ch8_case ptr-elem-raw-v2 Cargo.toml "$CH8_STUBS/v2" \
  --select swap_first_two_raw
ch8_case ptr-elem-tb Cargo.toml "$CH8_STUBS/v2" --select swap_first_two \
  --experimental-tree-borrows
ch8_finish ptr-elem-tb
