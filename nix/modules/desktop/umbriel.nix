{ config, dotfiles, ... }:

{
  # Second session next to niri, picked in ly. The nixpkgs module also sets up
  # its portal; Xwayland is built in, so no xwayland-satellite here.
  programs.umbriel.enable = true;

  hm.xdg.configFile = {
    "umbriel/config.toml".source = "${dotfiles}/umbriel/config.toml";
    # A user config replaces the packaged one entirely, so config.toml
    # includes it from here to keep the default keybinds and rules.
    "umbriel/base.toml".source = "${config.programs.umbriel.package}/share/umbriel/config.toml";
  };
}
