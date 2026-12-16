-- Copyright 2026 The Fuchsia Authors
--
-- Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
-- <LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
-- license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
-- This file may not be copied, modified, or distributed except according to
-- those terms.

-- Probe stub (v1): run only with `--allow-sorry-in-proof`. Reaching this
-- module means capture admitted the selected bodies.

module
prelude
public import Expected

namespace Proof

public theorem verify : Expected.claim := by
  sorry

end Proof
