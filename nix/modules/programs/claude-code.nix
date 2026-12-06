{ pkgs, dotfiles, ... }:

{
  hm.home.packages = [ pkgs.claude-code ];

  # Global instructions for every project, read from ~/.claude/CLAUDE.md.
  # Not XDG: Claude Code keeps everything in ~/.claude, so the rest of that
  # directory (settings.local.json, projects/, sessions/, credentials) stays
  # writable state — only this one file is a symlink into the store.
  #
  # It is therefore read-only: edit dotfiles/claude/CLAUDE.md and rebuild
  # instead of `/memory` or asking Claude to change the file in place.
  hm.home.file.".claude/CLAUDE.md".source = "${dotfiles}/claude/CLAUDE.md";
}
