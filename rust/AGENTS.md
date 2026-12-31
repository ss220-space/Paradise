# Rust (`rustlibs`)

Applies to `rust/`. The repo-wide rules are in the root [`AGENTS.md`](../AGENTS.md). How to build is in [`README.MD`](README.MD).

## What it is

- One `cdylib` crate, `rustlibs`, built for 32-bit targets because BYOND is 32-bit: `i686-unknown-linux-gnu` on Linux, `i686-pc-windows-msvc` by default on Windows ([`.cargo/config.toml`](.cargo/config.toml)).
- Modules are in [`src/`](src/) (atmos `milla`, `mapmanip`, `iconforge`, `tts`, `memory` and others). DM calls them through `RUSTLIB_CALL()` and the wrappers in [`code/__DEFINES/rust.dm`](../code/__DEFINES/rust.dm).
- This is separate from rust-g: DM loads that from `rust_g.dll` / `librust_g.so`, built from `ss220-space/rust-g-tg` ([`code/__DEFINES/rust_g.dm`](../code/__DEFINES/rust_g.dm)).

## Binaries

- The built libraries are tracked in git: `librustlibs.so`, `librustlibs_prod.so`, `tools/ci/librustlibs.so`, `rustlibs.dll`, `rustlibs_gnu.dll`. A contributor never commits them. After a Rust change, a maintainer comments `!build_rust` on the PR, and [`.github/workflows/build_rust.yml`](../.github/workflows/build_rust.yml) commits fresh binaries as "Rust Builder". Only collaborators, members and owners can trigger it.
- `librustlibs_prod.so` is built with `-C target-cpu=raptorlake` and loaded only when `PARADISE_PRODUCTION_HARDWARE` is defined (the `testmerge` branch). It crashes with SIGILL on older CPUs. The regular Linux build takes the `target-feature` list from [`.cargo/config.toml`](.cargo/config.toml) (AVX2, BMI2, FMA and others), so it also needs a Haswell-class or newer CPU; the CI Windows builds override it with `target-cpu=x86-64`.
- A local build in `rust/target/<target>/release/` takes priority over the tracked copies (`__detect_rustlib()` in `code/__DEFINES/rust.dm`).

## Rules

- `#[byond_fn]` (from `meowtonin`) catches a panic and raises it as a DM runtime, so a panic doesn't cross the FFI boundary. Still don't `unwrap()` or index on input from DM: return an error, or use `catch_panic()` ([`src/error/mod.rs`](src/error/mod.rs)) where DM should get an error value instead of a runtime.
- Treat every argument from DM as untrusted: file paths, sizes and indices can come from admin or player actions. Validate them before use.
- [`clippy.toml`](clippy.toml) lists std calls that are wrong inside BYOND's process, each with the reason. Where one is right, mark it with `#[expect(clippy::disallowed_methods, reason = "…")]`.
- CI runs `cargo clippy` and `cargo test` for the 32-bit Linux target when `rust/` changes ([`run_rust_checks.yml`](../.github/workflows/run_rust_checks.yml)). Clippy errors fail it, warnings don't.
- A change to an exported function's name or arguments needs the matching change in `code/__DEFINES/rust.dm` in the same PR.
