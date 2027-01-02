{
  homebrew = {
    onActivation.cleanup = "zap";
    brews = [
      "libgit2"
      "libomp"
      "libssh2"
      "libyaml"
      "llvm@22"
      "ruby"
      "rust"
    ];
  };
}
