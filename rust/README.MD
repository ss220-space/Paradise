# Paradise Rust Libraries

## Info

`rustlibs` moves work that is slow or impossible in DM into Rust: atmospherics (`milla`), map manipulation (`mapmanip`), icon generation (`iconforge`), TTS helpers and more; each module is a folder in [`src/`](src/). It is separate from rust-g, which this server loads from `rust_g.dll` / `librust_g.so`, built from [ss220-space/rust-g-tg](https://github.com/ss220-space/rust-g-tg).

Rules for changing this crate, how the tracked binaries are rebuilt and which CPUs they need are in [`AGENTS.md`](AGENTS.md).

## Building

BYOND is 32-bit, so build for a 32-bit target:

- Linux: `cargo build --release --target i686-unknown-linux-gnu` (install the target first with `rustup target add i686-unknown-linux-gnu`).
- Windows: `cargo build --release`; the default target `i686-pc-windows-msvc` comes from [`.cargo/config.toml`](.cargo/config.toml).

The server picks up a local build from `target/<target>/release/` before the tracked binaries.
