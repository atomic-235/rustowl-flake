{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  zlib,
}:

let
  data = builtins.fromJSON (builtins.readFile ./version.json);
  system = stdenv.hostPlatform.system;

  target =
    {
      x86_64-linux = "x86_64-unknown-linux-gnu";
      aarch64-linux = "aarch64-unknown-linux-gnu";
    }
    .${system} or (throw "rustowl: unsupported system ${system}");

  # The release bundles `rustowlc` under this channel and links that channel's
  # librustc_driver, so the sysroot next to the executable has to be a real
  # toolchain of the same channel.
  channel = data.toolchain;
  toolchainName = "${channel}-${target}";

  component =
    name:
    fetchurl {
      url = "https://static.rust-lang.org/dist/${name}-${channel}-${target}.tar.xz";
      hash = data.toolchainAssets.${system}.${name};
    };

  toolchain = stdenv.mkDerivation {
    name = "rustowl-toolchain-${toolchainName}";

    srcs = [
      (component "rustc")
      (component "rust-std")
      (component "cargo")
    ];
    sourceRoot = ".";

    dontStrip = true;

    nativeBuildInputs = [ autoPatchelfHook ];
    # libLLVM and rust-lld in the official components link libz
    buildInputs = [
      stdenv.cc.cc.lib
      zlib
    ];

    installPhase = ''
      runHook preInstall

      mkdir -p $out/bin $out/lib
      cp -r rustc-${channel}-${target}/rustc/bin/. $out/bin/
      cp -r rustc-${channel}-${target}/rustc/lib/. $out/lib/
      cp -r rust-std-${channel}-${target}/rust-std-${target}/lib/. $out/lib/
      cp -r cargo-${channel}-${target}/cargo/bin/. $out/bin/

      runHook postInstall
    '';
  };
in
stdenv.mkDerivation {
  pname = "rustowl";
  version = data.version;

  src = fetchurl {
    url = "https://github.com/cordx56/rustowl/releases/download/v${data.version}/rustowl-${target}.tar.gz";
    hash = data.assets.${system};
  };
  sourceRoot = ".";

  dontStrip = true;

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [
    stdenv.cc.cc.lib
    toolchain
  ];

  installPhase = ''
    runHook preInstall

    sysroot=$out/bin/sysroot/${toolchainName}
    mkdir -p $sysroot/bin

    install -Dm755 rustowl $out/bin/rustowl
    install -Dm755 sysroot/${toolchainName}/bin/rustowlc $sysroot/bin/rustowlc
    install -Dm644 man/rustowl.1 $out/share/man/man1/rustowl.1

    ln -s ${toolchain}/lib $sysroot/lib
    for f in ${toolchain}/bin/*; do
      ln -s "$f" $sysroot/bin/
    done
    # rustowl also probes the bare channel name; point it at the same sysroot
    # so it never falls back to downloading a toolchain of its own.
    ln -s ${toolchainName} $out/bin/sysroot/${channel}

    runHook postInstall
  '';

  meta = with lib; {
    description = "Visualize ownership and lifetimes in Rust";
    homepage = "https://github.com/cordx56/rustowl";
    license = licenses.mpl20;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "rustowl";
  };
}
