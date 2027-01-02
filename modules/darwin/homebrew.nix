let
  trusted = name: { inherit name; trusted = true; };
in
{
  homebrew = {
    enable = true;
    enableZshIntegration = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
    };

    taps = map trusted [
      "atlassian/homebrew-acli"
      "hashicorp/tap"
      "homebrew-zathura/zathura"
    ];

    brews = [
      "atlassian/homebrew-acli/acli"
      "aws-c-auth"
      "aws-c-cal"
      "aws-c-common"
      "aws-c-compression"
      "aws-c-event-stream"
      "aws-c-http"
      "aws-c-io"
      "aws-c-mqtt"
      "aws-c-s3"
      "aws-c-sdkutils"
      "aws-checksums"
      "awscli"
      "direnv"
      "gh"
      "gnupg"
      "hashicorp/tap/vault"
      "homebrew-zathura/zathura/zathura"
      "homebrew-zathura/zathura/zathura-pdf-poppler"
      "node"
      "pinentry"
      "pkgconf"
      "readline"
      "s2n"
      "uv"
      "wget"
      "xz"
    ];

    casks = [
      "betterdisplay"
      "firefox"
      "google-chrome"
      "rectangle"
      "wezterm"
    ];
  };
}
