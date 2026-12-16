#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 06: guard on the unwind path. Exit code: `guard-tb-unwind`.
source ../ch8-lib.sh
ch8_case scalar-guard-unwind Cargo.toml "$CH8_STUBS/v2" \
  --select count_then_panic --panic unwind
ch8_case guard-tb-nopanic Cargo.toml "$CH8_STUBS/v2" \
  --select shift_no_panic --panic unwind --experimental-tree-borrows
ch8_case guard-tb-unwind Cargo.toml "$CH8_STUBS/v2" \
  --select shift_into_place --panic unwind --experimental-tree-borrows
ch8_finish guard-tb-unwind
