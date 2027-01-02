{ pkgs, user, ... }:

{
  imports = [
    ./defaults.nix
    ./homebrew.nix
    ./rectangle.nix
  ];

  # Determinate Nix manages the daemon.
  nix.enable = false;

  nixpkgs.config.allowUnfree = true;
  nixpkgs.hostPlatform = "aarch64-darwin";

  system.primaryUser = user;
  system.stateVersion = 6;
  users.users.${user}.home = "/Users/${user}";

  fonts.packages = [ pkgs.nerd-fonts.hack ];

  system.activationScripts.extraActivation.text = ''
    /usr/bin/chflags nohidden "/Users/${user}/Library"
  '';

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    extraSpecialArgs = { inherit user; };
    users.${user} = ../home;
  };
}
