{ hostname, ... }:

let
  # ly's colormix palette per host. Format 0xSSRRGGBB,
  # SS = termbox styling byte (00 = plain color).
  # The PC is `nixos` here (`mainpc` only in dotfiles/).
  lyColors =
    if hostname == "nixos" then {
      colormix_col1 = "0x0014B8A6"; # teal
      colormix_col2 = "0x0010B981"; # emerald
      colormix_col3 = "0x00042F2E"; # deep teal
    } else {
      colormix_col1 = "0x005E81AC";
      colormix_col2 = "0x00B48EAD";
      colormix_col3 = "0x002E3440";
    };
in
{
  # Remembers the last user/session by default (save = true).
  services.displayManager.ly = {
    enable = true;
    settings = {
      animation = "colormix";
      # nixpkgs' ly module reads finalConfig.tty for the display-manager unit's
      # TTYPath but no longer provides a default -> eval fails without this.
      # 2 is ly's own upstream default.
      tty = 2;
    } // lyColors;
  };
}
