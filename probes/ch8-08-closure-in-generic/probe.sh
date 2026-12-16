#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 08: closure built inside a generic function. Exit code:
# `closure-in-generic`.
source ../ch8-lib.sh
ch8_case closure-nongeneric Cargo.toml "$CH8_STUBS/v2" --select sort_u64
ch8_case closure-in-generic Cargo.toml "$CH8_STUBS/v2" \
  --instantiate '{"path":"sort_by_lt","args":["u64"]}'
ch8_finish closure-in-generic
