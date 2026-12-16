#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.
# Probe 13: loops, pointer tuples, from_raw_parts_mut. Exit code:
# `for-range`.
source ../ch8-lib.sh
ch8_case while-index Cargo.toml "$CH8_STUBS/v1" --select sum_while
ch8_case for-array Cargo.toml "$CH8_STUBS/v1" --select sum_offsets
ch8_case ptr-tuple Cargo.toml "$CH8_STUBS/v2" --select advance_both
ch8_case from-raw-parts-tb Cargo.toml "$CH8_STUBS/v2" --select tail_sum \
  --experimental-tree-borrows
ch8_case for-range Cargo.toml "$CH8_STUBS/v1" --select sum_range
ch8_finish for-range
