{ inputs, ... }:

{
  # nixcord owns the Discord side: it installs the client and writes the
  # mod's settings.json / quickCss into its config dir on every switch.
  #
  # Three separate things, in case the names blur together:
  #   - Equicord — the *mod* (a Vencord fork with more plugins): a JS patch
  #     with plugins and themes, it starts nothing on its own.
  #   - Equibop — the *client* (a Vesktop fork): its own Electron app that
  #     loads Discord's web app with Equicord already inside. It never
  #     touches the official client's app.asar / discord_desktop_core — the
  #     exact machinery that broke in nixpkgs' discord 1.0.171.
  #   - nixcord — this *module*: the glue that puts the mod's settings under
  #     version control here instead of in ~/.config.
  # The import goes inside `hm`: nixcord's module is class "homeManager",
  # so it has to land in the Home Manager submodule, not next to the NixOS
  # modules (there is a nixosModules.nixcord too, but then the user has to be
  # named again with `programs.nixcord.user`).
  hm.imports = [ inputs.nixcord.homeModules.nixcord ];

  hm.programs.nixcord = {
    enable = true;

    # Only Equibop. The official client is deliberately not installed:
    # nixpkgs' discord 1.0.171 dies with "Cannot find module
    # 'discord_desktop_core'" (its new updater looks for the native modules
    # somewhere else than the wrapper links them). Set `discord.enable =
    # true; discord.equicord.enable = true;` to get it back — nixcord ships
    # its own Discord package, so it may well work where nixpkgs' doesn't.
    discord.enable = false;
    equibop.enable = true;

    # Plugin names here are nixcord's, which don't always match the labels in
    # the client: copy them from https://4evy.github.io/nixcord/#sec-options
    # Anything missing from that reference goes into `extraConfig`.
    config = {
      plugins = {
        # hideMedia.enable = true;
      };
      # useQuickCss = true;
    };

    # quickCss = '''';
  };
}
