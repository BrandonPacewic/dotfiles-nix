{ home, runCommand, direnv, git, git-lfs, procps, shellcheck, tmux, zsh }:

# Runs the built dotfiles, not the source files, in a throwaway home.
runCommand "dotfiles-e2e"
{
  nativeBuildInputs = [ direnv git git-lfs procps shellcheck tmux zsh ];
  HOME_FILES = home.home-files;
  SOURCE = ../.;
} ''
  bash ${./e2e.sh}
  touch $out
''
