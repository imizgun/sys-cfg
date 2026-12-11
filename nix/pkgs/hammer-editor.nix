# Upstream's prebuilt jpackage app-image. Not in nixpkgs: the package request
# (NixOS/nixpkgs#422824) was closed when package requests were dropped, and
# nobody wrote the PR. Building from source would mean Gradle 9 + Kotlin
# Multiplatform (android/ios/wear modules, Android SDK) behind a mitm-cache
# deps.json that has to be regenerated on every bump — upstream's own flatpak
# manifest builds with `--share=network`, so there is no offline recipe to
# borrow.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  alsa-lib,
  cairo,
  dbus,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libGL,
  libxkbcommon,
  pango,
  wayland,
  libx11,
  libxext,
  libxi,
  libxrender,
  libxtst,
}:

let
  sources = {
    x86_64-linux = {
      suffix = "x64";
      hash = "sha256-NIGwAm3i26jUVTANa0C+PsOgnOOCx8mVEh1QQ1pKx+Y=";
    };
    aarch64-linux = {
      suffix = "arm64";
      hash = "sha256-qrUvv28Dx6nNMPMD+yT0RNdYpWPFy6HzvrqCneRJlWM=";
    };
  };

  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "hammer-editor: unsupported platform ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation rec {
  pname = "hammer-editor";
  version = "4.0.3";

  src = fetchurl {
    url = "https://github.com/Darkrock-Studios/hammer-editor/releases/download/v${version}/hammer-${source.suffix}.tar.gz";
    inherit (source) hash;
  };

  sourceRoot = "hammer";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
  ];

  # A jlink runtime plus Compose Multiplatform's Skia bindings, both of which
  # need patching.
  buildInputs = [
    alsa-lib
    fontconfig
    freetype
    libGL
    libx11
    libxext
    libxi
    libxrender
    libxtst
    stdenv.cc.cc.lib
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/hammer
    cp -r . $out/lib/hammer

    install -Dm644 lib/hammer.png \
      $out/share/icons/hicolor/256x256/apps/studio.darkrock.hammer.png

    # Hammer 4.x draws its window through Nucleus/tao, whose native library is
    # unpacked from a jar into ~/.cache at startup — invisible to autoPatchelf,
    # so it has to find GTK through the loader at runtime.
    makeWrapper $out/lib/hammer/bin/hammer $out/bin/hammer \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          cairo
          dbus
          gdk-pixbuf
          glib
          gtk3
          libGL
          libxkbcommon
          pango
          wayland
        ]
      }

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "studio.darkrock.hammer";
      desktopName = "Hammer";
      genericName = "Story editor";
      comment = "A simple tool for building stories";
      exec = "hammer";
      icon = "studio.darkrock.hammer";
      categories = [
        "Office"
        "WordProcessor"
      ];
      startupWMClass = "com-darkrockstudios-apps-hammer-desktop-MainKt";
    })
  ];

  meta = {
    description = "Simple tool for building stories";
    homepage = "https://github.com/Darkrock-Studios/hammer-editor";
    changelog = "https://github.com/Darkrock-Studios/hammer-editor/releases/tag/v${version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "hammer";
    platforms = lib.attrNames sources;
  };
}
