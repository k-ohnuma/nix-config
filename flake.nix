{
  description = "k-ohnuma's nix configuration";

  inputs = {
    claude-plugins = {
      url = "github:anthropics/claude-plugins-official";
      flake = false;
    };
    herdr-src = {
      url = "github:herdrdev/herdr/v0.9.5";
      flake = false;
    };
    superpowers = {
      url = "github:obra/superpowers/v7.1.0";
      flake = false;
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # nixpkgs-darwin.url = "github:nixos/nixpkgs/nixpkgs-25.11-darwin";
    nixpkgs-darwin.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    # Temporary pin: newer awscli v1 dependencies fail runtime dependency checks.
    nixpkgs-codecommit.url = "github:nixos/nixpkgs/8c3cede7ddc26bd659d2d383b5610efbd2c7a16e";
    nix-darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    haumea = {
      url = "github:nix-community/haumea/v0.2.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vars.url = "path:./vars";
  };
  outputs = inputs: import ./outputs inputs;
}
