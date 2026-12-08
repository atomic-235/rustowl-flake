{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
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

  # The release bundles its `rustowlc` driver under this channel, and rustowl
  # looks for `sysroot/<channel>-<target>/` next to its own executable. Bump
  # together with `version.json` when upstream builds against another channel;
  # a mismatch fails the install loudly because the path is gone.
  toolchainChannel = "1.95.0";
  toolchainName = "${toolchainChannel}-${target}";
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
  buildInputs = [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall

    install -Dm755 rustowl $out/bin/rustowl
    install -Dm755 sysroot/${toolchainName}/bin/rustowlc $out/bin/sysroot/${toolchainName}/bin/rustowlc
    install -Dm644 man/rustowl.1 $out/share/man/man1/rustowl.1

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
