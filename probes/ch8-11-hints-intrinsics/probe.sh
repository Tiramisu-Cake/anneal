#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 11: hints. Exit code: `select-unpredictable`.
source ../ch8-lib.sh
ch8_case bool-as-usize Cargo.toml "$CH8_STUBS/v2" --select index_of_min
ch8_case if-else Cargo.toml "$CH8_STUBS/v1" --select min_val_if
ch8_case assert-unchecked Cargo.toml "$CH8_STUBS/v1" --select half_nonzero
ch8_case select-unpredictable Cargo.toml "$CH8_STUBS/v1" --select min_val
ch8_finish select-unpredictable
