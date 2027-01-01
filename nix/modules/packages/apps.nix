{ pkgs, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  hm.xdg.configFile."sss/config.toml".text = ''
    # Use the screenshot tool's built-in defaults.
  '';

  hm.home.packages = with pkgs; [
    # chat
    telegram-desktop
    # discord: Vencord-patched Electron client, no build to keep in step.
    # modules/programs/sunbird.nix has the Discord Phoenix + Sunbird setup.
    equibop

    # media
    loupe
    mpv
    obs-studio
    easyeffects

    # office / notes
    onlyoffice-desktopeditors
    obsidian
    hammer-editor
    # pkgs/strata.nix: upstream's release binary, not its flake's source build
    strata
    photocraft
    wordcraft

    # from their own flakes (flake.nix inputs)
    inputs.sonora.packages.${system}.default
    inputs.sss.packages.${system}.default
    inputs.ricture.packages.${system}.default
    inputs.wayzoomy.packages.${system}.default
  ];
}
