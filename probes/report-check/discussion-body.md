### Signal type

mir_coverage_refusal

### cargo-anneal version and target triple

cargo-anneal 0.0.0-dev (built from 30f745e, toolchain anneal-toolchain-30f745ebcf00-1f7a3997b2e7f11c) / x86_64-unknown-linux-gnu

### Closed-vocabulary JSON payload (for discoverability / MIR refusal)

```json
{
  "schema": "anneal-mir-refusal-v1",
  "cargo_anneal_version": "0.0.0-dev",
  "target_triple": "x86_64-unknown-linux-gnu",
  "mir_profile_version": 2,
  "signal_type": "mir_coverage_refusal",
  "status": "unsupported",
  "phase": "capture",
  "refusal_category": "raw_ptr_comparison",
  "hint_present": true,
  "occurrence_count": 6,
  "workaround_available": false,
  "workaround_cost_turns": "none"
}
```

### Domain-free Lean 4 statement, proof sketch, or context (optional)

```lean
-- Authored by an AI agent acting on Tiramisu-Cake's behalf.
--
-- Context. The verify-rust-std small-sort helpers
-- (library/core/src/slice/sort/shared/smallsort.rs) drive their loops with
-- raw-pointer cursors and stop on comparisons. There are six on five lines:
-- `region.as_ptr() != v_base`, `sift == begin`, `tail != v_end`,
-- `left < left_end`, and `left != left_end || right != right_end`.
-- Std code must be verified as written.
--
-- Draft #1114 admits `==` and `!=` on thin raw pointers under Tree Borrows
-- (same allocation, or both without one; otherwise fail closed). This
-- report covers what remains: ordering comparisons in both profiles, and
-- `==` / `!=` in Profile v2.
--
-- Reproducer (standalone crate, edition 2024):
-- https://github.com/Tiramisu-Cake/anneal/blob/146129b1ab3a39d7ad48b27eed88f4cc1d8ebeed/probes/ch8-01-raw-ptr-compare/src/lib.rs
--
--   pub fn ptr_lt(a: *const u64, b: *const u64) -> bool {
--       a < b
--   }
--
-- cargo anneal verify --manifest-path Cargo.toml --proof-dir proof \
--   --select ptr_lt --allow-sorry-in-proof
-- (stub spec, `sorry` proof; the run only asks whether capture admits it)
--
--   [1/6] Staging inputs and resolving request ... ok (10 ms)
--   [FAIL] VERIFICATION FAILED (unsupported in phase `capture`, exit 1)
--     Unsupported: 1 required item(s) outside supported MIR profile:
--       - `ptr_lt`: invalid comparison operand or destination types for
--         Lt: (RawPtr { mutability: Shared, pointee: Int(IntTy { width:
--         I64, signed: false }) }, RawPtr { mutability: Shared, pointee:
--         Int(IntTy { width: I64, signed: false }) }) -> Bool
--
-- The same refusal (for `Ne`) for a `while p != end` loop in Profile v2 and
-- with --experimental-tree-borrows. The `<` probe ran in Profile v2 only.
-- At 30f745e the capture check admits comparisons only on Int, Bool, Char,
-- Float and FnPtr operands (trusted/rustc-capture/src/ir/rvalues.rs,
-- BinOp::Eq..Ge arm); the #1114 diff adds Eq/Ne for raw pointers under Tree
-- Borrows only, so `<` stays refused there.
-- Control: the same walk counted by an index (no comparison) is captured
-- as Profile v2 and its stub claim elaborates.
--
-- Rewrites tried for `!=`:
--   p.addr() != end.addr()       refused: unsupported core/alloc call
--                                `core::ptr::const_ptr::<impl *const T>::addr`
--   core::ptr::eq(a, b)          refused: unsupported core/alloc call
--                                `core::ptr::eq` (draft #1116 adds rawPtrEq)
--   p as usize != end as usize   captured (Profile v2); exposes provenance
--
-- The binary-operator evaluator has no pointer case either. These two
-- theorems elaborated in `namespace Proof` of a proof module in the same
-- run (`open Trusted.MirAst Trusted.MirSemantics`):
-- https://github.com/Tiramisu-Cake/anneal/blob/146129b1ab3a39d7ad48b27eed88f4cc1d8ebeed/probes/ch8-01-raw-ptr-compare/proof-eval/Proof.lean
-- They cover `evalBinOp` only, not the operand fallbacks around it.

theorem ptrLtUnsupported :
    evalBinOp BinOp.lt (Val.ptr ⟨some 0, 0, .isize⟩)
      (Val.ptr ⟨some 0, 8, .isize⟩) = Except.error FaultKind.unsupported :=
  rfl

theorem ptrEqUnsupported :
    evalBinOp BinOp.eq (Val.ptr ⟨some 0, 0, .isize⟩)
      (Val.ptr ⟨some 0, 0, .isize⟩) = Except.error FaultKind.unsupported :=
  rfl

-- What would help: `<`, `<=`, `>`, `>=` on thin raw pointers of the same
-- pointee type, defined when both point into one allocation (compare
-- offsets) and failing closed otherwise, in Profile v2 and v3; and the
-- `==` / `!=` rule of #1114 in Profile v2 as well. The `ptrAddrEqV2`
-- decision in #1114 looks like the natural base for the ordering case.
```

### Pre-submission checks

- [X] This does NOT disclose a security vulnerability, sandbox bypass, `Trusted.*` soundness contradiction, or upstream `rustc`/LLVM/Lean 4 soundness bug.
- [X] For theory/discoverability signals, confirmed status against installed `share/anneal/theory/bundle-manifest.json`.
- [X] Clean-room and privacy-scrubbed: zero proprietary identifiers, `Spec.*`/`Captured.*` symbols, local paths, credentials, or private/internal hostnames (`cargo anneal report-upstream check` exited `0`).
- [X] If drafted with an AI agent, the title uses `[agent-report][<signal_type>]` and the body includes a visible AI authorship disclosure.
