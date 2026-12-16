#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.
# Probe 09b: SmallSort marker-trait specialization. Exit code: `allow-both`.
source ../ch8-lib.sh
ch8_case allow-min-spec Cargo.toml "$CH8_STUBS/v1" --select threshold_u64 \
  --allow-unstable-feature min_specialization
ch8_case allow-both Cargo.toml "$CH8_STUBS/v1" --select threshold_u64 \
  --allow-unstable-feature min_specialization,rustc_attrs
ch8_finish allow-both
