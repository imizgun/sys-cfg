{ appimageTools, fetchurl }:

let
  version = "1.4.328";
in
appimageTools.wrapType2 {
  pname = "orca";
  inherit version;

  src = fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${version}/orca-linux.AppImage";
    sha256 = "8ad740e2e31d96ba45c25e322fd38d06d5e2041b41d978b5e1d9400e25ee8702";
  };

  meta = {
    mainProgram = "orca";
    platforms = [ "x86_64-linux" ];
  };
}
