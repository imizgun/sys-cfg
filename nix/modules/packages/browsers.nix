{ pkgs, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  hm.home.packages = [
    pkgs.firefox
    inputs.zen-browser.packages.${system}.default # from its flake (flake.nix)
  ];
}
