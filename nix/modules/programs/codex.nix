{ pkgs, dotfiles, ... }:

{
  hm.home.packages = [ pkgs.codex ];

  hm.home.file.".codex/AGENTS.md".source = "${dotfiles}/agents/AGENTS.md";
}
