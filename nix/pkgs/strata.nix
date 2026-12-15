{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsNoGuiHook,
  writeText,
  cairo,
  gdk-pixbuf,
  glib,
  pango,
  poppler,
  libxkbcommon,
  alsa-lib,
  fontconfig,
  libpulseaudio,
  librsvg,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
  vulkan-loader,
  wayland,
  bubblewrap,
  coreutils,
  ffmpeg,
  ffmpegthumbnailer,
  imagemagick,
  libraw,
  squashfsTools,
  util-linux,
  xdg-utils,
}:

let
  # The updater refuses to touch an install that a package manager owns; the
  # store is read-only anyway, so say so instead of letting it fail at runtime.
  installSource = writeText "install-source.toml" ''
    manager = "Nix"
    package = "strata"
  '';

  helpers = [
    ffmpeg
    ffmpegthumbnailer
    imagemagick
    libraw
    squashfsTools
    util-linux
    coreutils
    fontconfig
  ];

  loadedLibraries = [
    wayland
    libxkbcommon
    vulkan-loader
    fontconfig
    libpulseaudio
    alsa-lib
    libx11
    libxcursor
    libxi
    libxrandr
    libxcb
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "strata";
  version = "1.4.0";

  src = fetchurl {
    url = "https://github.com/lgse/strata/releases/download/v${finalAttrs.version}/strata-${finalAttrs.version}-x86_64-unknown-linux-gnu.tar.gz";
    hash = "sha256-OQrKYsm3iwLgoATaQUMVTIAvfAYipHeQBMYP2WnNLqI=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsNoGuiHook
  ];

  buildInputs = [
    cairo
    gdk-pixbuf
    glib
    pango
    poppler
    libxkbcommon
    stdenv.cc.cc.lib
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 strata $out/bin/strata
    install -Dm644 io.github.lgse.Strata.svg \
      $out/share/icons/hicolor/scalable/apps/io.github.lgse.Strata.svg
    install -Dm644 io.github.lgse.Strata.desktop \
      $out/share/applications/io.github.lgse.Strata.desktop
    substituteInPlace $out/share/applications/io.github.lgse.Strata.desktop \
      --replace-quiet 'Exec=strata' "Exec=$out/bin/strata" \
      --replace-quiet 'Exec=/usr/bin/strata' "Exec=$out/bin/strata"

    install -Dm644 io.github.lgse.Strata.FileManager1.service \
      $out/share/strata/io.github.lgse.Strata.FileManager1.service
    substituteInPlace $out/share/strata/io.github.lgse.Strata.FileManager1.service \
      --replace-quiet /usr/bin/strata "$out/bin/strata"

    install -Dm644 ${installSource} $out/share/strata/install-source.toml
    install -Dm644 LICENSE $out/share/licenses/strata/LICENSE
    install -Dm644 THIRD_PARTY_LICENSES.md $out/share/licenses/strata/THIRD_PARTY_LICENSES.md

    runHook postInstall
  '';

  # The release binary is built for FHS, so the paths the source build bakes in
  # (sandbox root/helpers/pixbuf loaders) have to be handed over at launch
  # instead — these four are the run-time overrides strata accepts.
  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : ${lib.makeBinPath (helpers ++ [ bubblewrap xdg-utils ])}
      --set-default STRATA_SANDBOX_ROOT /nix/store
      --set-default STRATA_SANDBOX_PATH ${lib.makeBinPath helpers}
      --set-default STRATA_SANDBOX_PRLIMIT ${lib.getBin util-linux}/bin/prlimit
      --set-default STRATA_SANDBOX_GDK_PIXBUF_MODULE_FILE ${librsvg}/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache
    )
  '';

  # Appended to the RPATH of everything autoPatchelf touches. A `postFixup`
  # patchelf call would be undone here: runHook runs the postFixup attribute
  # before postFixupHooks, and autoPatchelf (a postFixupHook) then *sets* the
  # RPATH to what it found itself.
  # getLib: auto-patchelf appends a plain "/lib" to each entry, so a package
  # whose default output isn't the library one (fontconfig -> bin) would
  # otherwise contribute a path that doesn't exist.
  runtimeDependencies = map lib.getLib loadedLibraries;

  meta = {
    description = "Keyboard-first file manager for Linux (upstream release build)";
    homepage = "https://github.com/lgse/strata";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "strata";
  };
})
