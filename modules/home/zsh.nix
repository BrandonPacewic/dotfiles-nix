{ lib, live, pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    initContent = ''
      source ${pkgs.zsh-powerlevel10k}/share/zsh/themes/powerlevel10k/powerlevel10k.zsh-theme
      source ${../../home/.config/zsh/.zshrc}
    '';
  };

  home.packages = [ pkgs.zsh-powerlevel10k ];
  home.file.".zprofile".source = ../../home/.zprofile;
  home.file.".p10k.zsh".source = live ".p10k.zsh";

  home.activation.zshSecrets = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -f "$HOME/.config/zsh/secrets.zsh" ]; then
      run chmod 600 "$HOME/.config/zsh/secrets.zsh"
    fi
  '';
}
