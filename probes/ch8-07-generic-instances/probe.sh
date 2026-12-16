#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 07: generic instances. Exit code: `generic-root`.
source ../ch8-lib.sh
ch8_case via-root Cargo.toml "$CH8_STUBS/v2" --select use_both
ch8_case explicit Cargo.toml "$CH8_STUBS/v2" \
  --instantiate '{"path":"swap_lt","args":["u64"]}' \
  --instantiate '{"path":"swap_lt","args":["[u8; 17]"]}'
ch8_case generic-root Cargo.toml "$CH8_STUBS/v2" --select swap_lt
ch8_finish generic-root
