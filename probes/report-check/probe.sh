#!/usr/bin/env bash
# Copyright 2026 The Fuchsia Authors
#
# Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
# <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
# license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
# This file may not be copied, modified, or distributed except according to
# those terms.

set -u
cargo anneal --version
neutral=$(mktemp -d)
status=0
run() {
  echo "== $*"
  cargo anneal report-upstream check "$@" --json
  code=$?
  echo "== exit $code"
  [[ $code -eq 0 ]] || status=1
}
run --mode closed-vocab --schema anneal-mir-refusal-v1 --workspace "$neutral" \
  --input payload.json
run --mode synthetic --workspace "$neutral" --input discussion-body.md
run --mode synthetic --workspace "$neutral" --input comment-63.md
exit $status
