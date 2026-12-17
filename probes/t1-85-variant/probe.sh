#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

# Probe t1-85: fieldless enum variant literal. Capture always runs at
# `-Copt-level=0`. Exit code: the `issue` case.
source ../t1-lib.sh
work="$(mktemp -d)"
mkdir "$work/src" && cp src/lib.rs "$work/src/" || exit 2
cd "$work" || exit 2
out="$(mktemp -d)"
t1_capture control "$out/r1b" \
  --crate-root src/lib.rs --crate-name repro1b \
  --edition 2024 --target x86_64-unknown-linux-gnu \
  --source-file src/lib.rs --select workaround_via_const
t1_capture issue "$out/r1a" \
  --crate-root src/lib.rs --crate-name repro1a \
  --edition 2024 --target x86_64-unknown-linux-gnu \
  --source-file src/lib.rs --select direct_variant_literal
t1_finish issue
