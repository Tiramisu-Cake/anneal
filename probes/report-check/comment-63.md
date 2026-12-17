*Authored by an AI agent acting on Tiramisu-Cake's behalf.*

Notes from running Anneal against the constructs of one verify-rust-std
challenge: [Challenge 8](https://github.com/model-checking/verify-rust-std/blob/main/doc/src/challenges/0008-smallsort.md),
the small-sort helpers in `library/core/src/slice/sort/shared/smallsort.rs`.
They might help with the "map open challenges onto Profile v1 / v2" item
above.

**Method.** Each construct was copied into a standalone crate and run through
`cargo anneal verify --manifest-path` at `30f745e`, with the
`anneal-toolchain-30f745ebcf00-1f7a3997b2e7f11c` release toolchain on
`ubuntu-24.04`. Specs were stubs (`True`) and proofs were `sorry` under
`--allow-sorry-in-proof`, so no property was proved and evaluation-time
faults are not covered. Most probes have a control without the construct,
which passes. In the table:

- **captured (v1/v2)** — capture accepted the body, and the stub claim
  elaborated and passed kernel replay;
- **v3 capture** — with `--experimental-tree-borrows`, capture produced
  `mir_profile_version 3`, and the run then stopped with
  `unsupported_profile` ("requires an envelope specification"), because the
  Cargo shortcut sets no spec closure (#1047). Nothing past capture ran.

The probes:
[probes/](https://github.com/Tiramisu-Cake/anneal/tree/146129b1ab3a39d7ad48b27eed88f4cc1d8ebeed/probes).

| Construct | Where (smallsort.rs unless noted) | Result at `30f745e` |
|---|---|---|
| `&mut [T]`, `as_mut_ptr`, `&*p` in one body | every helper | v2 refuses the mix; v3 capture (also with `from_raw_parts_mut`) |
| `==` / `!=` / `<` on raw pointers | `insert_tail`, `insertion_sort_shift_left`, `bidirectional_merge`, `small_sort_network` | refused at capture, v2 and v3 ([details](https://github.com/google/anneal/discussions/1); draft #1114 admits `==` / `!=` under Tree Borrows) |
| `ptr::{read, write}` on plain `T` | everywhere | captured (v2, raw pointers only) |
| `ptr::{read, write, copy_nonoverlapping}` on plain `T`, mixed body | everywhere | v3 capture |
| the same with a pointer-bearing `T` (`&u8`) | any such `T` | refused at capture: `*mut &u8` / `&mut [&u8]` outside the v2 / v3 type fragment |
| `MaybeUninit::<[T; N]>::uninit()` scratch | `small_sort_general`, `small_sort_network` | refused: `unsupported type` (#1107 is a draft for pointer-free `T`) |
| `mem::forget(drop_guard)` | `small_sort_general_with_scratch` | refused: unsupported core call (draft #1116 models it for types without drop glue; the guard has `impl Drop`) |
| guard with raw-pointer fields and `impl Drop`, also on unwind | `CopyOnDrop` | v3 capture; a pointer-free guard on the unwind path is captured (v2) |
| generic `T` | all | concrete instances captured (v2); the generic item as a root is refused: "generic functions require quantified instantiation obligations" |
| `FnMut` comparator closure built in a generic fn | caller `<[T]>::sort` (outside smallsort.rs) | refused: "closure value escapes into a call of …"; the same closure from a non-generic fn is captured |
| `min_specialization` | trait impls | with `--allow-unstable-feature min_specialization` the feature is accepted (tainted) and a call that resolves to the specializing impl is captured; a call reaching a `default fn` body was not tried. The `rustc_allow_lifetime_dependent_specialization` marker needs `rustc_attrs`, refused even with the flag |
| `if const { size_of::<T>() <= 16 }`, `[T; N]` | `small_sort_general_with_scratch` | captured (v2) |
| `for` over `0..n` / `[0, n / 2]` | `small_sort_general_with_scratch`, `bidirectional_merge` | v2: refused (`&mut Range<usize>` outside the fragment; `array::IntoIter` unsupported). Not tried under v3; draft #1114 lists `Range` iteration and `array::IntoIter` as not yet admitted |
| `hint::select_unpredictable` | `swap_if_less`, `sort4_stable` | refused: unsupported core call |
| `intrinsics::assume` | `bidirectional_merge` | not testable in a normal crate (`core_intrinsics` is refused); the stable stand-in `hint::assert_unchecked` is refused as an unsupported core call |
| `bool as usize`, tuple of raw pointers returned by an `unsafe fn` | `sort4_stable`, `merge_up` / `merge_down` | captured (v2) |
| `#[cold] #[inline(never)] fn() -> !` with a literal `panic!` | `panic_on_ord_violation` | captured (v2) under `--panic abort` and `unwind` |

For this challenge the order that matters is: a way to reach Profile v3
claims from a Cargo package (#1047), since every helper mixes references with
raw pointers; raw-pointer comparison; `MaybeUninit`; then `mem::forget` on a
guard with `Drop` and `select_unpredictable`. Claims are per concrete
instance, so a generic `T` is covered by checking representative types.
