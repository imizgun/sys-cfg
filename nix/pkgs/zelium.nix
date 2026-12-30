# Zelium (dev) — upstream's prebuilt Linux development build, patched to run on
# NixOS. There is no source build here: Zelium is a patch series on top of
# Helium's Chromium tree, so building it means building Chromium.
#
# Upstream install (README) is "unpack zelium-dev.tar.zst into ~/.local/share
# and run its ./install"; that script only writes a .desktop file and icons
# pointing at the unpacked folder, which is what installPhase does below.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  zstd,

  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  libdrm,
  libgbm,
  libxkbcommon,
  nspr,
  nss,
  pango,
  systemd, # libudev
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libxtst,

  # dlopen'ed at run time, invisible to autoPatchelf
  gtk3,
  libglvnd,
  libva,
  libxkbfile,
  libxcursor,
  libxi,
  libxshmfence,
  mesa,
  pciutils,
  pipewire,
  speechd-minimal,
  vulkan-loader,
  wayland,

  xdg-utils,
}:

let
  # Chromium looks these up with dlopen (GTK/Wayland/GL/VA-API/screen share),
  # so nothing in the tree NEEDs them and autoPatchelf can't see them.
  loadedLibraries = [
    gtk3
    glib
    pango
    cairo
    libglvnd
    mesa
    libva
    vulkan-loader
    wayland
    libxkbcommon
    libxkbfile
    libxcursor
    libxi
    libxshmfence
    libx11
    libxcb
    pipewire
    speechd-minimal
    systemd
    cups
    expat
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "zelium-dev";
  # The "dev" tag is a rolling asset: upstream replaces zelium-dev.tar.zst in
  # place, so the date is the version and the hash has to be refreshed by hand
  # (nix-prefetch-url <url>) when you want a newer build.
  version = "0-unstable-2026-12-19";

  src = fetchurl {
    url = "https://github.com/zeliumhq/zelium/releases/download/dev/zelium-dev.tar.zst";
    hash = "sha256-XMdT3ctLWJ6w0zzcxnzAcETC/XxNyfbCMlp9Qnkirag=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    makeWrapper
    zstd
  ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    glib
    libdrm
    libgbm
    libxkbcommon
    nspr
    nss
    pango
    systemd
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxtst
    stdenv.cc.cc.lib
  ];

  # ui/qt is only loaded on a Qt desktop, through libqt{5,6}_shim.so; GTK is the
  # default everywhere else. Pulling in both Qt majors to keep autoPatchelf
  # happy would roughly double the closure, so the shims stay unresolved.
  autoPatchelfIgnoreMissingDeps = [
    "libQt5Core.so.5"
    "libQt5Gui.so.5"
    "libQt5Widgets.so.5"
    "libQt6Core.so.6"
    "libQt6Gui.so.6"
    "libQt6Widgets.so.6"
  ];

  unpackPhase = ''
    runHook preUnpack
    zstd -dc $src | tar -x
    runHook postUnpack
  '';

  sourceRoot = "zelium-dev";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/zelium-dev
    cp -r . $out/share/zelium-dev/

    # Upstream's menu installer: the store entry below does its job.
    rm $out/share/zelium-dev/install

    for size in 16 22 24 32 48 64 128 256; do
      install -Dm644 icons/$size.png \
        $out/share/icons/hicolor/''${size}x$size/apps/zelium-dev.png
    done

    # zelium-dev is upstream's launcher: it points the profile at
    # ~/.config/zelium-dev and turns off hardware video decoding (a component
    # build crashes its GPU process on the first frame otherwise).
    patchShebangs $out/share/zelium-dev/zelium-dev
    makeWrapper $out/share/zelium-dev/zelium-dev $out/bin/zelium-dev \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath loadedLibraries} \
      --prefix PATH : ${lib.makeBinPath [ xdg-utils pciutils ]}

    # Startup boost writes an autostart entry running $ZELIUM_LAUNCHER, which
    # must be the wrapper and not the bare script inside the store.
    substituteInPlace $out/share/zelium-dev/zelium-dev \
      --replace-fail 'export ZELIUM_LAUNCHER=$launcher' \
                     "export ZELIUM_LAUNCHER=$out/bin/zelium-dev"

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "zelium-dev";
      desktopName = "Zelium (dev)";
      genericName = "Web Browser";
      exec = "zelium-dev %U";
      icon = "zelium-dev";
      startupWMClass = "zelium-dev";
      categories = [ "Network" "WebBrowser" ];
      mimeTypes = [
        "text/html"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ];
      actions = {
        new-window = {
          name = "New Window";
          exec = "zelium-dev --new-window";
        };
        new-private-window = {
          name = "New Incognito Window";
          exec = "zelium-dev --incognito";
        };
        quit = {
          name = "Quit Zelium";
          exec = "zelium-dev --zelium-quit";
        };
      };
    })
  ];

  # Chromium's own strip would be fine, but the tree is a component build with
  # ~560 shared objects; stripping it costs minutes and saves nothing useful.
  dontStrip = true;

  meta = {
    description = "Native, sidebar-first Chromium browser built on Helium (development build)";
    homepage = "https://github.com/zeliumhq/zelium";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = "zelium-dev";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
