{
  description = "Brandon's macOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    private.url = "path:./private";
  };

  outputs = { self, nix-darwin, home-manager, private, ... }:
    let
      system = "aarch64-darwin";

      mkMac = user: modules: nix-darwin.lib.darwinSystem {
        specialArgs = { inherit user; };
        modules = [
          home-manager.darwinModules.home-manager
          ./modules/darwin
          private.darwinModules.default
        ] ++ modules;
      };

      inherit (self.darwinConfigurations) personal work;
    in
    {
      darwinConfigurations = {
        personal = mkMac "brandon" [ ./hosts/personal.nix ];
        work = mkMac "brandonpacewic" [ ./hosts/work.nix private.darwinModules.work ];
      };

      checks.${system} = {
        personal = personal.system;
        work = work.system;
        e2e = personal.pkgs.callPackage ./tests {
          home = personal.config.home-manager.users.brandon;
        };
      };
    };
}
