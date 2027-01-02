{ lib, ... }:

{
  programs.git = {
    enable = true;
    ignores = lib.splitString "\n" (builtins.readFile ../../home/.config/git/ignore);
    lfs.enable = true;
    signing.format = null;
    settings = {
      user = {
        name = "BrandonPacewic";
        email = "92102436+BrandonPacewic@users.noreply.github.com";
      };

      alias = {
        co = "checkout";
        s = "status --short --branch --untracked-files=no --ignore-submodules=all";
        amend = "commit --amend -C HEAD";
        undo = "reset --soft HEAD^";
        pr = "!gh pr create --fill-verbose";
        squash = "!gh pr merge --squash --delete-branch --auto";
        out = "!git co mega && git pull";
        ls = "log --pretty=format:\"%C(yellow)%h%Cred%d\\ %Creset%s%Cblue\\ [%cn]\" --decorate";
        ll = "log --pretty=format:\"%C(yellow)%h%Cred%d\\ %Creset%s%Cblue\\ [%cn]\" --decorate --numstat";
        url = ''!f() { u=$(git remote get-url origin | sed 's#git@github.com:#https://github.com/#'); echo "$u" | tee /dev/tty; case $(uname) in Darwin) echo "$u" | pbcopy;; Linux) echo "$u" | xclip -sel clip 2>/dev/null || echo "$u" | xsel -ib 2>/dev/null;; esac; }; f'';
        ssh = ''!f() { u=$(git remote get-url origin | sed 's#^https://github.com/#git@github.com:#'); echo "$u" | tee /dev/tty; case $(uname) in Darwin) echo "$u" | pbcopy;; Linux) echo "$u" | xclip -sel clip 2>/dev/null || echo "$u" | xsel -ib 2>/dev/null;; esac; }; f'';
      };

      core = {
        editor = "nvim";
        pager = "delta";
        fsmonitor = false;
      };
      color.ui = true;
      diff = {
        compactionHeuristic = true;
        algorithm = "histogram";
      };
      help.autocorrect = 3;
      merge = {
        log = true;
        conflictstyle = "zdiff3";
      };
      push = {
        default = "current";
        autoSetupRemote = true;
      };
      pull = {
        default = "current";
        rebase = false;
      };
      fetch.prune = true;
      hub.protocol = "ssh";
      advice.statusHints = false;
      init.defaultBranch = "mega";
      feature.manyFiles = true;
      status.submoduleSummary = false;
      rerere.enabled = true;
      "url \"ssh://git@github.com/\"".pushInsteadOf = "https://github.com/";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      dark = true;
      features = "side-by-side line-numbers decorations";
      syntax-theme = "Dracula";
      commit-decoration-style = "bold box";
      commit-style = "raw";
      file-style = "bold yellow";
      file-decoration-style = "none";
      hunk-header-style = "omit";
      hunk-header-decoration-style = "underline";
      hyperlinks = true;
      "side-by-side" = {
        side-by-side = true;
        line-numbers = true;
      };
      decorations = {
        commit-decoration-style = "bold box";
        file-style = "bold yellow";
        file-decoration-style = "none";
        hunk-header-decoration-style = "underline";
      };
    };
  };
}
