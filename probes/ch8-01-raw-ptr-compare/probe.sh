#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe 01: raw-pointer comparison. Exit code: the `ne-loop` case.
source ../ch8-lib.sh
ch8_case lt Cargo.toml "$CH8_STUBS/v2" --select ptr_lt
ch8_case ne-loop-tb Cargo.toml "$CH8_STUBS/v2" --select distance_by_walk \
  --experimental-tree-borrows
ch8_case control Cargo.toml "$CH8_STUBS/v2" --select walk_n
ch8_case eval-lemma Cargo.toml proof-eval --select walk_n
ch8_case ne-addr Cargo.toml "$CH8_STUBS/v2" --select distance_by_addr
ch8_case ne-cast Cargo.toml "$CH8_STUBS/v2" --select distance_by_cast
ch8_case ptr-eq Cargo.toml "$CH8_STUBS/v2" --select ptr_eq
ch8_case ne-loop Cargo.toml "$CH8_STUBS/v2" --select distance_by_walk
ch8_finish ne-loop
