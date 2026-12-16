#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 10: inline const and const-sized arrays. Exit code: `inline-const`.
source ../ch8-lib.sh
ch8_case plain-if Cargo.toml "$CH8_STUBS/v2" --select pick_plain_both
ch8_case inline-const Cargo.toml "$CH8_STUBS/v2" --select pick_both
ch8_finish inline-const
