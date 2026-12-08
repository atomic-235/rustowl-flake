# rustowl-flake

[RustOwl](https://github.com/cordx56/rustowl) — ownership and lifetime
visualisation for Rust — packaged from the upstream release binaries.

Nothing is rebuilt: the flake pins the version and the sha256 of each upstream
asset in `version.json`, and installs the binaries with `autoPatchelfHook`.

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

`rustowlc` is built against the Rust channel named in the sysroot directory
(`toolchainChannel` in `package.nix`, currently `1.95.0`) and links that
channel's `librustc_driver-*.so`. This flake does **not** ship a toolchain:
rustowl downloads and unpacks the matching one itself on first run. So the
binaries are pinned by Nix, the toolchain is not.

## Updates

Bump `version` and the asset hashes in `version.json`, and `toolchainChannel`
in `package.nix` when upstream builds against another channel. There is no CI
workflow for this yet.

Supported: `x86_64-linux`, `aarch64-linux`.
