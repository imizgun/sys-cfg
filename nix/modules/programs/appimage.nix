{ ... }:

{
  # Runs AppImages, which expect an FHS system, through appimage-run.
  # binfmt registers it with the kernel, so `./App.AppImage` (or a double
  # click) works directly. A missing library goes in via:
  #   package = pkgs.appimage-run.override { extraPkgs = pkgs: [ ... ]; };
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
}
