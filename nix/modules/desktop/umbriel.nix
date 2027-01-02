{ config, dotfiles, inputs, pkgs, ... }:

let
  pollenPackages = inputs.pollen.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  # Second session next to niri, picked in ly. The nixpkgs module also sets up
  # its portal; Xwayland is built in, so no xwayland-satellite here.
  programs.umbriel = {
    enable = true;
    package = pollenPackages.umbriel;
    portalPackage = pollenPackages.xdg-desktop-portal-umbriel;
  };

  hm.xdg.configFile = {
    "umbriel/config.toml".source = "${dotfiles}/umbriel/config.toml";
    "umbriel/cfg" = {
      source = "${dotfiles}/umbriel/cfg";
      recursive = true;
    };
    # Keep the packaged defaults with the standalone Win binding removed.
    "umbriel/base.toml".source = pkgs.runCommand "umbriel-base.toml" { } ''
      sed '/^"Mod"[[:space:]]*=/d' \
        ${config.programs.umbriel.package}/share/umbriel/config.toml > "$out"
    '';
  };
}
