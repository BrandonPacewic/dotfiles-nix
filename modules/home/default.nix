{ config, lib, pkgs, user, ... }:

let
  tree = path: {
    source = ../../home + "/${path}";
    recursive = true;
  };
  live = path: config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/.dotfiles/home/${path}";
in
{
  imports = [
    ./git.nix
    ./zsh.nix
  ];

  # Links to the checkout, so edits apply without a rebuild.
  _module.args = { inherit live; };

  home = {
    username = user;
    homeDirectory = "/Users/${user}";
    stateVersion = "24.11";
    sessionPath = [ "$HOME/.cargo/bin" ];
    sessionVariables.NPM_CONFIG_REGISTRY = lib.mkDefault "https://registry.npmjs.org/";

    packages = with pkgs; [
      git-lfs
      jq
      neovim
      ripgrep
      tectonic
      tmux
    ];

    file = {
      ".config/alacritty" = tree ".config/alacritty";
      ".config/ghostty" = tree ".config/ghostty";
      ".config/nvim" = tree ".config/nvim";
      ".config/wezterm" = tree ".config/wezterm";

      ".config/gh/config.yml".source = ../../home/.config/gh/config.yml;
      ".config/nix/nix.conf".source = ../../home/.config/nix/nix.conf;
      ".config/tmux/tmux.conf".source = ../../home/.config/tmux/tmux.conf;
      ".config/zathura/zathurarc".source = ../../home/.config/zathura/zathurarc;
      ".gnupg/gpg-agent.conf".source = ../../home/.gnupg/gpg-agent.conf;
      ".local/bin/music.sh".source = ../../home/.local/bin/music.sh;
      ".ssh/config".source = ../../home/.ssh/config;
      ".vimrc".source = ../../home/.vimrc;

      ".config/graphite/aliases".source = live ".config/graphite/aliases";
      ".config/graphite/user_config".source = live ".config/graphite/user_config";
    };
  };

  # Activation runs under sudo, where Nix is not on PATH.
  nix.enable = true;
  nix.package = pkgs.nix;
}
