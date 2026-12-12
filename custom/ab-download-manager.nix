{ pkgs, lib, ... }:

let
  pname = "ab-download-manager";
  version = "1.11.4";
  runtimeLibraries = with pkgs; [
    stdenv.cc.cc.lib
    alsa-lib
    fontconfig
    freetype
    gtk3
    libGL
    libx11
    libxext
    libxi
    libxkbcommon
    libxrender
    libxtst
    wayland
    zlib
  ];
in
pkgs.stdenv.mkDerivation {
  inherit pname version;

  src = pkgs.fetchurl {
    url = "https://github.com/amir1376/ab-download-manager/releases/download/v${version}/ABDownloadManager_${version}_linux_x64.tar.gz";
    hash = "sha256-M8SzNHJRjB8Lgpw4jvEU+DY4BUk7jGfh54aI9YDvp0E=";
  };

  nativeBuildInputs = with pkgs; [
    autoPatchelfHook
    copyDesktopItems
    makeWrapper
  ];
  buildInputs = runtimeLibraries;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    appDir="$out/opt/${pname}"
    mkdir -p "$appDir" "$out/bin"
    cp -r bin lib "$appDir/"
    install -Dm644 lib/ABDownloadManager.png "$out/share/pixmaps/${pname}.png"
    makeWrapper "$appDir/bin/ABDownloadManager" "$out/bin/${pname}" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibraries}"

    runHook postInstall
  '';

  desktopItems = [
    (pkgs.makeDesktopItem {
      name = "com.abdownloadmanager";
      desktopName = "AB Download Manager";
      exec = pname;
      icon = pname;
      startupWMClass = "com-abdownloadmanager-desktop-AppKt";
      categories = [
        "Network"
        "FileTransfer"
      ];
    })
  ];

  meta = {
    description = "Desktop download manager with queues and browser integration";
    homepage = "https://github.com/amir1376/ab-download-manager";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
  };
}
