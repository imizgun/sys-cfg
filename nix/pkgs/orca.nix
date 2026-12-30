{ appimageTools, fetchurl }:

let
  pname = "orca";
  version = "1.4.328";
  src = fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${version}/orca-linux.AppImage";
    sha256 = "8ad740e2e31d96ba45c25e322fd38d06d5e2041b41d978b5e1d9400e25ee8702";
  };
  appimage = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm644 ${appimage}/orca-ide.desktop "$out/share/applications/orca-ide.desktop"
    substituteInPlace "$out/share/applications/orca-ide.desktop" \
      --replace-fail 'Exec=AppRun %U' "Exec=$out/bin/orca %U"
    mkdir -p "$out/share/icons"
    cp -r ${appimage}/usr/share/icons/hicolor "$out/share/icons/"
  '';

  meta = {
    mainProgram = "orca";
    platforms = [ "x86_64-linux" ];
  };
}
