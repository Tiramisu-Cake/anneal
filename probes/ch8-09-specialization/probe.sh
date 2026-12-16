#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 09: min_specialization + default fn. Exit code: `allow-flag`.
source ../ch8-lib.sh
ch8_case no-flag Cargo.toml "$CH8_STUBS/v1" --select threshold_u64
ch8_case allow-flag Cargo.toml "$CH8_STUBS/v1" --select threshold_u64 \
  --allow-unstable-feature min_specialization
ch8_finish allow-flag
