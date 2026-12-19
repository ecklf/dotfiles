{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
}: let
  releases = {
    aarch64-darwin = {
      platform = "macos-aarch64";
      sha256 = "a1f799cb78d43198de20aa1eca492fdbcc9a291dbfa24b2a183a2f80fa81d3eb";
    };
    x86_64-darwin = {
      platform = "macos-x86_64";
      sha256 = "5b839e25648152e8d434f834e93652a48e1c6ab0dd8be6ee838b6212f7097997";
    };
    aarch64-linux = {
      platform = "linux-aarch64";
      sha256 = "4577b9ee7bdd052a4ff77301b7205ddf39fad1ad7060a1535e9a9b18ef015bfa";
    };
    x86_64-linux = {
      platform = "linux-x86_64";
      sha256 = "60aed37d851e524c262187e4b7a3403ed6a85581f0dbf735a1f71b01467a22b1";
    };
  };
  release = releases.${stdenvNoCC.hostPlatform.system};
in
  stdenvNoCC.mkDerivation rec {
    pname = "vercel-fx";
    version = "0.0.21";

    src = fetchurl {
      url = "https://github.com/vercel-labs/fx/releases/download/v${version}/fx-${release.platform}.tar.gz";
      inherit (release) sha256;
    };

    sourceRoot = ".";
    dontBuild = true;
    # Preserve upstream's signed macOS binaries and static Linux binaries.
    dontFixup = true;
    nativeBuildInputs = [makeWrapper];

    installPhase = ''
      runHook preInstall
      install -Dm755 fx "$out/libexec/vercel-fx"
      makeWrapper "$out/libexec/vercel-fx" "$out/bin/vercel-fx" \
        --set-default FX_AUTO_UPGRADE 0 \
        --prefix FX_SKILL_SYMLINK_AUTHORITIES : /nix/store
      install -Dm644 LICENSE "$out/share/licenses/vercel-fx/LICENSE"
      install -Dm644 THIRD_PARTY_NOTICES.md "$out/share/licenses/vercel-fx/THIRD_PARTY_NOTICES.md"
      runHook postInstall
    '';

    meta = {
      description = "Minimal native coding agent from Vercel Labs";
      homepage = "https://github.com/vercel-labs/fx";
      license = lib.licenses.asl20;
      mainProgram = "vercel-fx";
      platforms = builtins.attrNames releases;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    };
  }
