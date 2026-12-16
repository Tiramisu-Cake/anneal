<!-- Copyright 2026 The Fuchsia Authors

Licensed under a BSD-style license <LICENSE-BSD>, Apache License, Version 2.0
<LICENSE-APACHE or https://www.apache.org/licenses/LICENSE-2.0>, or the MIT
license <LICENSE-MIT or https://opensource.org/licenses/MIT>, at your option.
This file may not be copied, modified, or distributed except according to
those terms. -->

# Ch8 probes

Put each probe in `probes/<name>/` with a `probe.sh` entry point. CI runs
`bash ./probe.sh` from that directory, in bytewise name order. Each probe
has 1,800 seconds. Standard output and standard error go to
`probe-logs/<name>.log`. Let the script return the verifier's exit code so
the Actions summary can report it.

The `ubuntu-24.04` runner has the checkout-built `cargo-anneal` and the
omnibus versions of `cargo`, `rustc`, `rustdoc`, `lean`, and `lake` on `PATH`
ahead of system tools. `XDG_CACHE_HOME` points to the job's Anneal
installation, which supplies the capture driver and prebuilt Lean modules.
`CARGO_HOME` is a job-local directory and `LC_ALL=C`. `GITHUB_WORKSPACE`
points to the checkout and `RUNNER_TEMP` is available for temporary files.

Each verification probe is a self-contained Cargo package. Include an empty
`[workspace]` section in its `Cargo.toml` to keep it out of the enclosing
Anneal workspace. Use one library or binary target and place `Spec.lean` and
`Proof.lean` in `proof/`. From `probe.sh`, follow the Cargo-package form of the
CLI documented in the user guide. [Anneal user guides](../docs/guide/README.md),
[MIR verifier alpha](../docs/alpha.md#try-a-proof).

```bash
exec cargo anneal verify --manifest-path Cargo.toml --proof-dir proof
```

If the probe needs an explicit compilation request, use the request form with
paths relative to `request.json`. [Out-of-tree modules and requests](../docs/extensibility-quickstart.md#1-out-of-tree-modules-with-cargo-anneal-verify-rustc).

```bash
exec cargo anneal verify --request request.json
```

`control-smoke` checks CLI discovery with `cargo anneal --version`.
