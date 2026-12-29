# NixOS module (see modules/default.nix): the user side lives in `hm.imports`
# below, where Home Manager's own `config` and `lib.hm` are in scope.
{ pkgs, ... }:

let
  # Discord Phoenix is shipped as a brotli-compressed `.distro` tarball, pinned
  # here to the build Sunbird itself pins in https://assets.sunbird.tools/discord.json
  # (`distros.linux-x86_64`). Phoenix is on the `stable` channel now, so the
  # build no longer carries a date stamp that makes it refuse to start; the old
  # `development` builds expired a couple of weeks after release.
  #
  # To update: read that discord.json for the distro version/url/sha256, and
  # https://github.com/sunbird-tools/sunbird/releases/latest for Sunbird. The
  # `discord_loaders` map in Sunbird's version.json lists builds the newest
  # loader dropped, so keep the two in step rather than bumping one alone.
  phoenixVersion = "2.0.101321";
  sunbirdVersion = "0.8.5";
  # fakenitro and friends moved out of Sunbird's own site tarball into
  # https://github.com/sunbird-tools/plugins.
  sunbirdPluginsVersion = "0.5.1";

  phoenixDistro = pkgs.fetchurl {
    url = "https://stable.dl2.discordapp.net/distro/phoenix/stable/linux/x64/${phoenixVersion}/full.distro";
    hash = "sha256-UMvHljG9H0JvAbd1MzwMLVeapOVlwifYu7X+OMYShXc=";
  };

  sunbirdSite = pkgs.fetchurl {
    url = "https://github.com/sunbird-tools/sunbird/releases/download/v${sunbirdVersion}/site.tar.gz";
    hash = "sha256-vBFBAgF/J5qO6DpEYQ6GCUAtp5Q5kuys1qECgP8RVbs=";
  };

  fakenitroPlugin = pkgs.fetchurl {
    url = "https://github.com/sunbird-tools/plugins/releases/download/v${sunbirdPluginsVersion}/fakenitro.wasm";
    hash = "sha256-MX//h1juyHsDyqW4dIkhWMn78f1U+Lh9rWRwJHk5B+w=";
  };

  discordPhoenix =
    pkgs.runCommand "discord-phoenix-${phoenixVersion}"
      {
        nativeBuildInputs = [ pkgs.brotli ];
      }
      ''
        mkdir -p "$out"
        brotli -dc "${phoenixDistro}" | tar -x -C "$out" --strip-components=1 files
      '';

  sunbirdAssets = pkgs.runCommand "sunbird-assets-${sunbirdVersion}" { } ''
    mkdir -p "$out"
    tar -xzf "${sunbirdSite}" -C "$out" --strip-components=1 \
      plugins/libphoenix-linux-x86_64.so \
      plugins/desktop-themes.wasm \
      plugins/native-titlebar.wasm \
      plugins/no-telemetry.wasm \
      plugins/scroll-speed-fix.wasm \
      plugins/silent-typing.wasm
    cp "${fakenitroPlugin}" "$out/fakenitro.wasm"
  '';

  # Discord's own packages carry no icon (only the AppImage installed one), and
  # the stable `.distro` dropped share/icons, so ship Sunbird's own logo —
  # the same square SVG its installer writes (scripts/sunbird-linux.sh).
  sunbirdIcon = pkgs.writeText "tools.sunbird.Sunbird.svg" ''
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120">
      <rect x="4" y="4" width="112" height="112" rx="26" fill="#2b2d31"/>
      <circle cx="74" cy="36" r="17" fill="#f2b04e"/>
      <path d="M16 82 C 35 56, 52 56, 63 74 C 74 56, 91 54, 105 66" fill="none" stroke="#f2f2f0" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/>
    </svg>
  '';

  sunbirdDesktopItem = pkgs.makeDesktopItem {
    name = "sunbird";
    desktopName = "Sunbird";
    genericName = "Internet Messenger";
    comment = "Discord Phoenix with Sunbird";
    icon = "tools.sunbird.Sunbird";
    exec = "sunbird %u";
    terminal = false;
    startupNotify = true;
    startupWMClass = "com.discord.libdiscord";
    categories = [
      "Network"
      "InstantMessaging"
    ];
    mimeTypes = [ "x-scheme-handler/discord" ];
  };

  # Discord Phoenix bundles a native GPUI binary plus CEF helpers and dynamically loads
  # graphics, Wayland, and audio libraries at runtime, so run it inside an FHS environment
  # with Sunbird's loader preloaded directly into the client process.
  sunbird = pkgs.buildFHSEnv {
    pname = "sunbird";
    version = "${sunbirdVersion}-phoenix-${phoenixVersion}";

    targetPkgs =
      p: with p; [
        alsa-lib
        at-spi2-atk
        at-spi2-core
        atk
        bzip2
        cairo
        cups
        curl
        dbus
        expat
        fontconfig
        freetype
        gdk-pixbuf
        glib
        gtk3
        harfbuzz
        libappindicator-gtk3
        libcap
        libdbusmenu-gtk3
        libdrm
        libffi
        libgbm
        libglvnd
        libnotify
        libpulseaudio
        libsecret
        libuuid
        libva
        libx11
        libxcb
        libxcb-image
        libxcb-keysyms
        libxcb-render-util
        libxcb-wm
        libxcomposite
        libxcursor
        libxdamage
        libxext
        libxfixes
        libxi
        libxkbcommon
        libxrandr
        libxrender
        libxscrnsaver
        libxshmfence
        libxtst
        mesa
        nspr
        nss
        openssl
        pango
        pciutils
        pipewire
        python3
        stdenv.cc.cc.lib
        systemd
        udev
        vulkan-loader
        wayland
        xdg-utils
        xz
        zlib
        zstd
      ];

    runScript = pkgs.writeShellScript "sunbird-run" ''
      export LD_PRELOAD="${sunbirdAssets}/libphoenix-linux-x86_64.so''${LD_PRELOAD:+:$LD_PRELOAD}"
      exec "${discordPhoenix}/bin/discord-phoenix" "$@"
    '';

    extraInstallCommands = ''
      mkdir -p "$out/share/applications" "$out/share/icons/hicolor/scalable/apps"
      install -m 644 "${sunbirdIcon}" \
        "$out/share/icons/hicolor/scalable/apps/tools.sunbird.Sunbird.svg"
      # Only Discord's AppImage ever carried icons; copy them when a build has them.
      if [ -d "${discordPhoenix}/share/icons" ]; then
        cp -r "${discordPhoenix}/share/icons/"* "$out/share/icons/"
      fi
      cp "${sunbirdDesktopItem}/share/applications/sunbird.desktop" "$out/share/applications/"
    '';
  };

in
{
  hm.imports = [
    (
      { config, lib, ... }:
      let
        sunbirdHome = "${config.xdg.dataHome}/discord-phoenix/sunbird";

        defaultLauncherConf = pkgs.writeText "sunbird-launcher.conf" ''
          onboarded=true
          auto_start=false
          start_minimized=false
          auto_update=false
          patch_build_expiry=true
          developer_mode=false
          channel=stable
        '';

        defaultThemesJson = pkgs.writeText "sunbird-themes.json" (
          builtins.toJSON {
            active = "rosepuccin.theme.css";
          }
        );
      in
      {
        home.packages = [ sunbird ];

        xdg.dataFile = {
          "discord-phoenix/sunbird/plugins/desktop-themes.wasm".source =
            "${sunbirdAssets}/desktop-themes.wasm";
          "discord-phoenix/sunbird/plugins/fakenitro.wasm".source = "${sunbirdAssets}/fakenitro.wasm";
          "discord-phoenix/sunbird/plugins/native-titlebar.wasm".source =
            "${sunbirdAssets}/native-titlebar.wasm";
          "discord-phoenix/sunbird/plugins/no-telemetry.wasm".source = "${sunbirdAssets}/no-telemetry.wasm";
          "discord-phoenix/sunbird/plugins/scroll-speed-fix.wasm".source =
            "${sunbirdAssets}/scroll-speed-fix.wasm";
          "discord-phoenix/sunbird/plugins/silent-typing.wasm".source = "${sunbirdAssets}/silent-typing.wasm";
        };

        # Seed mutable Sunbird state once so Sunbird's settings UI can update it without fighting read-only store links.
        home.activation.sunbirdConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run mkdir -p "${sunbirdHome}/themes"
          if [ ! -e "${sunbirdHome}/launcher.conf" ]; then
            run install -m 644 "${defaultLauncherConf}" "${sunbirdHome}/launcher.conf"
          fi
          if [ ! -e "${sunbirdHome}/themes.json" ]; then
            run install -m 644 "${defaultThemesJson}" "${sunbirdHome}/themes.json"
          fi
        '';
      }
    )
  ];
}
