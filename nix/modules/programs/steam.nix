{ pkgs, lib, ... }:

{
  # Steam with Millennium (pkgs.steamWithMillennium from nixpkgs).
  programs.steam = lib.mkIf pkgs.stdenv.hostPlatform.isx86_64 {
    enable = true;

    package = pkgs.steamWithMillennium.override {
      extraPkgs = _: [
        pkgs.kdePackages.breeze
      ];
    };
  };
}
