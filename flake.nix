{
  description = "Kyle's flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    nix-darwin.url = "github:nix-darwin/nix-darwin";
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";
    nixos-wsl = {
      url = "github:nix-community/nixos-wsl";
    };
    disko.url = "github:nix-community/disko";
    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
    ponytail = {
      url = "github:DietrichGebert/ponytail/v4.13.0";
      flake = false;
    };
    humanizer = {
      url = "github:blader/humanizer/v4.0.0";
      flake = false;
    };
    cursor-plugins = {
      url = "github:cursor/plugins";
      flake = false;
    };
    pstack = {
      url = "github:backnotprop/pstack";
      flake = false;
    };

    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nixos-wsl.inputs.nixpkgs.follows = "nixpkgs";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    rex.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      nix-darwin,
      nixpkgs,
      nix-homebrew,
      home-manager,
      nixos-wsl,
      disko,
      ...
    }:
    {
      darwinConfigurations."macos" = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = { inherit inputs; };
        modules = [
          ./darwin
          nix-homebrew.darwinModules.nix-homebrew
          home-manager.darwinModules.home-manager
        ];
      };

      nixosConfigurations."wsl" = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./wsl
          nixos-wsl.nixosModules.wsl
          home-manager.nixosModules.home-manager
        ];
      };

      nixosConfigurations."server" = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./server
          disko.nixosModules.disko
          home-manager.nixosModules.home-manager
        ];
      };

      formatter = nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" ] (
        system: nixpkgs.legacyPackages.${system}.nixfmt-tree
      );
    };
}
