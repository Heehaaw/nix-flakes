{ lib
, stdenvNoCC
, fetchurl
, unzip
, metadata
,
}:

let
  pname = "bettertouchtool";
  version = metadata.version;
  # Older metadata has no file_name; those releases followed the version-build pattern.
  fileName = metadata.file_name or "btt${version}-${metadata.build}.zip";
in
stdenvNoCC.mkDerivation {
  inherit pname version;

  src = fetchurl {
    # folivora.ai/releases keeps every past build; the Sparkle appcast serves the same file from llo.ai.
    urls = [
      "https://folivora.ai/releases/${fileName}"
      "https://bttreleases.llo.ai/${fileName}"
    ];
    name = "${pname}-${version}-${metadata.build}.zip";
    hash = metadata.hash;
  };

  nativeBuildInputs = [ unzip ];

  sourceRoot = ".";

  # The release zip ships a notarized, signed app bundle; avoid fixups that would break the signature.
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications"
    mv BetterTouchTool.app "$out/Applications/BetterTouchTool.app"

    runHook postInstall
  '';

  meta = {
    description = "Tool to customise input devices and automate computer systems";
    homepage = "https://folivora.ai/";
    license = lib.licenses.unfree;
    # The release zip is a universal (arm64 + x86_64) binary.
    platforms = [ "aarch64-darwin" "x86_64-darwin" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
