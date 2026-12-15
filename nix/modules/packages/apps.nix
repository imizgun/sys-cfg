{ pkgs, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  hm.home.packages = with pkgs; [
    # chat
    telegram-desktop
    # discord: modules/programs/sunbird.nix (Discord Phoenix + Sunbird)

    # media
    loupe
    mpv
    obs-studio
    easyeffects

    # office / notes
    onlyoffice-desktopeditors
    obsidian
    hammer-editor
    photocraft
    wordcraft

    # from their own flakes (flake.nix inputs)
    inputs.sonora.packages.${system}.default
    inputs.ricture.packages.${system}.default
    inputs.wayzoomy.packages.${system}.default
    inputs.strata.packages.${system}.default
  ];
}
