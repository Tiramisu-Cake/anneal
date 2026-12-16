#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 05: drop guard and mem::forget. Exit code: `forget-guard-tb`.
source ../ch8-lib.sh
ch8_case forget-scalar Cargo.toml "$CH8_STUBS/v1" --select forget_scalar
ch8_case drop-guard-tb Cargo.toml "$CH8_STUBS/v2" --select move_always \
  --experimental-tree-borrows
ch8_case forget-guard-tb Cargo.toml "$CH8_STUBS/v2" --select move_or_keep \
  --experimental-tree-borrows
ch8_finish forget-guard-tb
