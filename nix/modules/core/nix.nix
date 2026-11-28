{ inputs, username, ... }:

{
  nix.settings = {
    extra-substituters = [ "https://sonora.cachix.org" ];
    extra-trusted-public-keys = [ "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q=" ];
    auto-optimise-store = true;
    experimental-features = [ "nix-command" "flakes" ];
  };

  nixpkgs.config.allowUnfree = true;
  # Flake evaluation is pure, so NIXPKGS_ALLOW_INSECURE=1 in the environment is
  # ignored (it would need `--impure`): insecure packages have to be permitted
  # here. Drop an entry once nixpkgs ships a version that is no longer marked.
  nixpkgs.config.permittedInsecurePackages = [
    "rider-2026.2.4" # CVE-2026-111497, https://github.com/NixOS/nixpkgs/issues/590447
  ];
  # Package fixes, own packages (pkgs/), `pkgs.master` — see overlays/default.nix.
  nixpkgs.overlays = import ../../overlays { inherit inputs; };

  # Lets generic dynamically-linked Linux binaries run unmodified (e.g. Zed's
  # auto-downloaded rust-analyzer, rustup toolchains) instead of failing with
  # "cannot execute: required file not found".
  programs.nix-ld.enable = true;

  # nh: nicer nixos-rebuild (diff of what changes, progress tree, confirm).
  #   nh os switch            build + activate (NH_FLAKE points at this repo)
  #   nh os switch --update   nix flake update first
  #   nh os test / boot       activate without a boot entry / only on reboot
  #   nh search <name>        search nixpkgs
  programs.nh = {
    enable = true;
    flake = "/home/${username}/sys-cfg/nix";
    # Replaces nix.gc: removes old generations + garbage weekly, but keeps the
    # last 5 generations whatever their age (nix.gc kept only "< 14 days").
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 14d --keep 5";
    };
  };
}
