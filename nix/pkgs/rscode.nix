# RSCode — VS Code rebuilt in Rust: the workbench is drawn with GPUI (wgpu,
# Vulkan/GL), webviews go through WebKitGTK, and the extension host runs on the
# `bun` shipped next to the binary. Upstream's release tarball, patched for
# NixOS; rscode.app's download buttons point at these same GitHub releases.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsHook3,

  cairo,
  glib,
  glib-networking,
  gtk3,
  libsoup_3,
  libxkbcommon,
  libxcb,
  openssl,
  sqlite,
  webkitgtk_4_1,

  # dlopen'ed at run time (wgpu, winit-style windowing), invisible to autoPatchelf
  vulkan-loader,
  libglvnd,
  wayland,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  fontconfig,
  freetype,

  xdg-utils,
}:

let
  loadedLibraries = [
    vulkan-loader
    libglvnd
    wayland
    libxkbcommon
    libx11
    libxcb
    libxcursor
    libxi
    libxrandr
    fontconfig
    freetype
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "rscode";
  version = "1.151.0.4";

  src = fetchurl {
    url = "https://github.com/rokartur/rscode/releases/download/v${finalAttrs.version}/RSCode-${finalAttrs.version}-linux-x64.tar.gz";
    hash = "sha256-BcIbpzIy3NViZIeKftoy4AIOuPokb/aVXjqD4rlRZbI=";
  };

  sourceRoot = "RSCode-linux-x64";

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    cairo
    glib
    glib-networking # TLS for WebKit webviews
    gtk3
    libsoup_3
    libxkbcommon
    libxcb
    openssl
    sqlite
    webkitgtk_4_1
    stdenv.cc.cc.lib # kerberos.node / spdlog.node
  ];

  # Upstream's bin/rscode is VS Code's Electron CLI shim
  # (ELECTRON_RUN_AS_NODE + out/cli.js), and there is no Electron or cli.js
  # here: the Rust binary takes the arguments itself, so bin/rscode (the
  # wrapper below) runs it directly.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/rscode
    cp -r rscode bun resources $out/share/rscode/

    install -Dm644 rscode.png $out/share/icons/hicolor/512x512/apps/rscode.png
    install -Dm644 com.rokartur.rscode.desktop \
      $out/share/applications/com.rokartur.rscode.desktop
    substituteInPlace $out/share/applications/com.rokartur.rscode.desktop \
      --replace-fail 'Exec=rscode' "Exec=$out/bin/rscode"

    runHook postInstall
  '';

  # The wrapper (GIO modules, GSettings schemas for WebKitGTK) execs the real
  # binary in share/rscode, which finds bun and resources/ next to itself.
  dontWrapGApps = true;
  preFixup = ''
    makeWrapper $out/share/rscode/rscode $out/bin/rscode \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : ${lib.makeBinPath [ xdg-utils ]}
  '';

  # Appended to the RPATH autoPatchelf writes (see strata.nix for why this and
  # not a postFixup patchelf); getLib for packages whose default output isn't
  # the library one.
  runtimeDependencies = map lib.getLib loadedLibraries;

  # Rust/bun binaries with symbols; stripping ~230 MB costs time for nothing.
  dontStrip = true;

  meta = {
    description = "Visual Studio Code, rebuilt in Rust (upstream release build)";
    homepage = "https://rscode.app";
    downloadPage = "https://github.com/rokartur/rscode/releases";
    license = lib.licenses.asl20;
    platforms = [ "x86_64-linux" ];
    mainProgram = "rscode";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
