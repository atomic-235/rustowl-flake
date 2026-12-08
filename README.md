# rustowl-flake

[RustOwl](https://github.com/cordx56/rustowl) — ownership and lifetime
visualisation for Rust — packaged from the upstream release binaries.

Nothing is compiled: the flake pins the version and the sha256 of every
upstream asset in `version.json`, and installs the binaries with
`autoPatchelfHook`.

## Packages

| Attribute | Contents |
|---|---|
| `packages.<system>.default` | `rustowl` |
| `packages.<system>.rustowl` | alias of `default` |

`overlays.default` provides `pkgs.rustowl`.

## Usage

```nix
{
  inputs.rustowl-flake.url = "github:atomic-235/rustowl-flake";
  inputs.rustowl-flake.inputs.nixpkgs.follows = "nixpkgs";
}
```

```nix
nixpkgs.overlays = [ inputs.rustowl-flake.overlays.default ];
# pkgs.rustowl
```

## Layout

The release tarball carries two executables: `rustowl` and its `rustowlc`
driver under `sysroot/<channel>-<target>/bin/`. Both are installed, with
`rustowlc` placed next to `rustowl` under the same sysroot name, because
rustowl resolves the driver relative to its own path.

## Toolchain

`rustowlc` links the `librustc_driver-*.so` of the channel it was built
against, so the sysroot next to it has to be a complete toolchain of that
channel. The flake fetches the matching official Rust components (`rustc`,
`rust-std`, `cargo`) for `toolchain` in `version.json`, patches them the same
way, and lays them out as that sysroot. Nothing is downloaded at runtime.

## Updates

Bump `version` and the asset hashes in `version.json`; bump `toolchain` and
`toolchainAssets` when upstream builds against another channel. There is no CI
workflow for this yet.

Supported: `x86_64-linux`, `aarch64-linux`.
